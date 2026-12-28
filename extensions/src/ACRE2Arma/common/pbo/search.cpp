#include "search.hpp"
#include <sstream>
#include <iterator>
#include <algorithm>
#include <regex>
#include <future>

#define NT_SUCCESS(x) ((x) >= 0)
#define STATUS_INFO_LENGTH_MISMATCH 0xc0000004

#define SystemHandleInformation 16
#define SystemHandleInformationEx 64

#define ObjectBasicInformation 0
#define ObjectNameInformation 1
#define ObjectTypeInformation 2

typedef NTSTATUS(NTAPI *_NtQuerySystemInformation)(
    ULONG SystemInformationClass,
    PVOID SystemInformation,
    ULONG SystemInformationLength,
    PULONG ReturnLength
    );
typedef NTSTATUS(NTAPI *_NtDuplicateObject)(
    HANDLE SourceProcessHandle,
    HANDLE SourceHandle,
    HANDLE TargetProcessHandle,
    PHANDLE TargetHandle,
    ACCESS_MASK DesiredAccess,
    ULONG Attributes,
    ULONG Options
    );
typedef NTSTATUS(NTAPI *_NtQueryObject)(
    HANDLE ObjectHandle,
    ULONG ObjectInformationClass,
    PVOID ObjectInformation,
    ULONG ObjectInformationLength,
    PULONG ReturnLength
    );

typedef struct _UNICODE_STRING
{
    USHORT Length;
    USHORT MaximumLength;
    PWSTR Buffer;
} UNICODE_STRING, *PUNICODE_STRING;

typedef struct _SYSTEM_HANDLE
{
    ULONG ProcessId;
    BYTE ObjectTypeNumber;
    BYTE Flags;
    USHORT Handle;
    PVOID Object;
    ACCESS_MASK GrantedAccess;
} SYSTEM_HANDLE, *PSYSTEM_HANDLE;

typedef struct _SYSTEM_HANDLE_EX
{
    PVOID Object;
    HANDLE ProcessId;
    HANDLE Handle;
    ULONG GrantedAccess;
    USHORT CreatorBackTraceIndex;
    USHORT ObjectTypeIndex;
    ULONG HandleAttributes;
    ULONG Reserved;
} SYSTEM_HANDLE_EX, *PSYSTEM_HANDLE_EX;

typedef struct _SYSTEM_HANDLE_INFORMATION
{
    ULONG HandleCount;
    SYSTEM_HANDLE Handles[1];
} SYSTEM_HANDLE_INFORMATION, *PSYSTEM_HANDLE_INFORMATION;

typedef struct _SYSTEM_HANDLE_INFORMATION_EX
{
    ULONG_PTR HandleCount;
    ULONG_PTR Reserved;
    SYSTEM_HANDLE_EX Handles[1];
} SYSTEM_HANDLE_INFORMATION_EX, *PSYSTEM_HANDLE_INFORMATION_EX;

typedef enum _POOL_TYPE
{
    NonPagedPool,
    PagedPool,
    NonPagedPoolMustSucceed,
    DontUseThisType,
    NonPagedPoolCacheAligned,
    PagedPoolCacheAligned,
    NonPagedPoolCacheAlignedMustS
} POOL_TYPE, *PPOOL_TYPE;

typedef struct _OBJECT_TYPE_INFORMATION
{
    UNICODE_STRING Name;
    ULONG TotalNumberOfObjects;
    ULONG TotalNumberOfHandles;
    ULONG TotalPagedPoolUsage;
    ULONG TotalNonPagedPoolUsage;
    ULONG TotalNamePoolUsage;
    ULONG TotalHandleTableUsage;
    ULONG HighWaterNumberOfObjects;
    ULONG HighWaterNumberOfHandles;
    ULONG HighWaterPagedPoolUsage;
    ULONG HighWaterNonPagedPoolUsage;
    ULONG HighWaterNamePoolUsage;
    ULONG HighWaterHandleTableUsage;
    ULONG InvalidAttributes;
    GENERIC_MAPPING GenericMapping;
    ULONG ValidAccess;
    BOOLEAN SecurityRequired;
    BOOLEAN MaintainHandleCount;
    USHORT MaintainTypeList;
    POOL_TYPE PoolType;
    ULONG PagedPoolUsage;
    ULONG NonPagedPoolUsage;
} OBJECT_TYPE_INFORMATION, *POBJECT_TYPE_INFORMATION;

PVOID GetLibraryProcAddress(LPCSTR LibraryName, LPCSTR ProcName)
{
    return GetProcAddress(GetModuleHandleA(LibraryName), ProcName);
}

namespace acre {
    namespace pbo {

        bool search::index_files() {
            return index_files(".*");
        }

        const size_t pbo_worker_thread_count = 16;
        using pbo_worker_result = std::tuple<std::vector<std::pair<std::string, std::string>>, std::vector<std::string>>;

        pbo_worker_result pbo_worker_thread(const std::vector<std::string>& pbo_file_paths, const size_t offset, const std::regex& txt_regex) {
            std::vector<std::pair<std::string, std::string>> filePairs;
            std::vector<std::string> fileErrors;

            std::ifstream pbo_stream;
            for (size_t pbo_index = offset; pbo_index < pbo_file_paths.size(); pbo_index += pbo_worker_thread_count) {
                pbo_stream.open(pbo_file_paths[pbo_index], std::ios::binary | std::ios::in);
                if (!pbo_stream.good()) {
                    fileErrors.push_back(pbo_file_paths[pbo_index]);
                } else {
                    acre::pbo::archive _archive(pbo_stream);
                    for (const acre::pbo::entry_p& entry : _archive.entries) {
                        if (!entry->filename.empty()) {
                            if (std::regex_match(entry->filename, txt_regex)) {
                                std::string full_virtual_path = _archive.info->header["prefix"] + "\\" + entry->filename;
                                std::transform(full_virtual_path.begin(), full_virtual_path.end(), full_virtual_path.begin(), ::tolower);
                                filePairs.emplace_back(full_virtual_path, pbo_file_paths[pbo_index]);
                            }
                        }
                    }
                };
                pbo_stream.close();
            }
            return { filePairs, fileErrors };
        }

        bool search::index_files(const std::string& filter) {
            std::regex txt_regex(filter);

            if (_active_pbo_list.size() < 1)
                return false;

            std::vector<std::future<pbo_worker_result>> fWorkers;
            for (size_t workerIndex = 0; workerIndex < pbo_worker_thread_count; workerIndex++) {
               fWorkers.emplace_back(std::async(std::launch::async, &pbo_worker_thread, _active_pbo_list, workerIndex, txt_regex));
            }
            for (auto& worker : fWorkers) {
                std::vector<std::pair<std::string, std::string>> filePairs;
                std::vector<std::string> fileErrors;
                std::tie(filePairs, fileErrors) = worker.get();
                for (const auto& error_file_name : fileErrors) { LOG(ERROR) << "Cannot open file - " << error_file_name; }
                _file_pbo_index.insert(filePairs.begin(), filePairs.end());
            }

            LOG(INFO) << "PBO Index complete [" << _active_pbo_list.size() << " PBOs] [" << _file_pbo_index.size() << " files]";

            return true;
        }

        search::search(const std::string & filter) {
            generate_pbo_list();
            index_files(filter);
        }

        search::search() {
            generate_pbo_list();
            index_files();
        }

        bool search::generate_pbo_list() {
            LOG(INFO) << "Generating PBO List";
            NTSTATUS status;
            PSYSTEM_HANDLE_INFORMATION_EX handleInfo;
            ULONG handleInfoSize = 0x10000;
            HANDLE pid;
            HANDLE processHandle;
            ULONG i;

            _NtQuerySystemInformation NtQuerySystemInformation =
                (_NtQuerySystemInformation)GetLibraryProcAddress("ntdll.dll", "NtQuerySystemInformation");
            _NtDuplicateObject NtDuplicateObject =
                (_NtDuplicateObject)GetLibraryProcAddress("ntdll.dll", "NtDuplicateObject");
            _NtQueryObject NtQueryObject =
                (_NtQueryObject)GetLibraryProcAddress("ntdll.dll", "NtQueryObject");

            if (!NtQuerySystemInformation || !NtDuplicateObject || !NtQueryObject)
                return false;

            pid = (HANDLE)GetCurrentProcessId();
            processHandle = (HANDLE)GetCurrentProcess();

            handleInfo = (PSYSTEM_HANDLE_INFORMATION_EX)malloc(handleInfoSize);
            while ((status = NtQuerySystemInformation(
                SystemHandleInformationEx,
                handleInfo,
                handleInfoSize,
                NULL
                )) == STATUS_INFO_LENGTH_MISMATCH)
                handleInfo = (PSYSTEM_HANDLE_INFORMATION_EX)realloc(handleInfo, handleInfoSize *= 2);

            /* NtQuerySystemInformation stopped giving us STATUS_INFO_LENGTH_MISMATCH. */
            if (!NT_SUCCESS(status))
            {
                LOG(ERROR) << "Error opening object for pbo search";
                free(handleInfo);
                return false;
            }
            //LOG(INFO) << "Handles obtained!";
            for (i = 0; i < handleInfo->HandleCount; i++)
            {
                SYSTEM_HANDLE_EX handle = handleInfo->Handles[i];
                HANDLE dupHandle = NULL;
                POBJECT_TYPE_INFORMATION objectTypeInfo;
                PVOID objectNameInfo;
                UNICODE_STRING objectName;
                ULONG returnLength;

                /* Check if this handle belongs to the PID the user specified. */
                if (handle.ProcessId != pid) {
                    //LOG(INFO) << "PID MISMATCH: " << (DWORD)handle.ProcessId << " != " << (DWORD)pid;
                    continue;
                }
                    

                /* Duplicate the handle so we can query it. */
                if (!NT_SUCCESS(NtDuplicateObject(
                    processHandle,
                    (HANDLE)handle.Handle,
                    GetCurrentProcess(),
                    &dupHandle,
                    0,
                    0,
                    0
                    )))
                {
                    //LOG(INFO) << "FAILED TO DUPLICATE OJBECT";
                    continue;
                }

                /* Do not try to get the path of objects which are not disk
                files. NtQueryObject and GetFinalPathNameByHandle will hang if
                the specified handle is not of the type FILE_TYPE_DISK. */
                if (GetFileType(dupHandle) != FILE_TYPE_DISK) {
                    CloseHandle(dupHandle);
                    continue;
                }

                /* Query the object type. */
                objectTypeInfo = (POBJECT_TYPE_INFORMATION)malloc(0x1000);
                if (!NT_SUCCESS(NtQueryObject(
                    dupHandle,
                    ObjectTypeInformation,
                    objectTypeInfo,
                    0x1000,
                    NULL
                    )))
                {
                    //LOG(INFO) << "FAILED TO QUERY OJBECT";
                    CloseHandle(dupHandle);
                    continue;
                }

                /* Query the object name (unless it has an access of
                0x0012019f, on which NtQueryObject could hang. */
                if (handle.GrantedAccess == 0x0012019f)
                {
                    //LOG(INFO) << "ACCESS == 0x0012019f";
                    free(objectTypeInfo);
                    CloseHandle(dupHandle);
                    continue;
                }

                objectNameInfo = malloc(0x1000);
                if (!NT_SUCCESS(NtQueryObject(
                    dupHandle,
                    ObjectNameInformation,
                    objectNameInfo,
                    0x1000,
                    &returnLength
                    )))
                {
                    //LOG(INFO) << "THE FUCK...";
                    /* Reallocate the buffer and try again. */
                    objectNameInfo = realloc(objectNameInfo, returnLength);
                    if (!NT_SUCCESS(NtQueryObject(
                        dupHandle,
                        ObjectNameInformation,
                        objectNameInfo,
                        returnLength,
                        NULL
                        )))
                    {
                        //LOG(INFO) << "... IS THIS SHIT?";
                        free(objectTypeInfo);
                        free(objectNameInfo);
                        CloseHandle(dupHandle);
                        continue;
                    }
                }

                /* Cast our buffer into an UNICODE_STRING. */
                objectName = *(PUNICODE_STRING)objectNameInfo;
               
                

                /* Print the information! */
                if (objectName.Length)
                {
                    std::wstring tmp_type(objectTypeInfo->Name.Buffer);
                    std::wstring tmp_name(objectName.Buffer);
                    
                    std::string object_type(tmp_type.begin(), tmp_type.end());
                    std::string object_name(tmp_name.begin(), tmp_name.end());
                    //LOG(INFO) << "File: " << object_name;
                    if (object_type == "File" && object_name.find(".pbo") != object_name.npos) {
                        char buffer[MAX_PATH];
                        // Returns the required size if the path does not fit, buffer is not usable then
                        const DWORD path_length = GetFinalPathNameByHandle(dupHandle, buffer, sizeof(buffer), VOLUME_NAME_DOS);

                        //LOG(INFO) << "Pbo: " << buffer;
                        if (path_length > 0 && path_length < sizeof(buffer)) {
                            _active_pbo_list.push_back(std::string(buffer, path_length));
                        }
                    }
                }

                free(objectTypeInfo);
                free(objectNameInfo);
                CloseHandle(dupHandle);
            }

            free(handleInfo);

            return true;
        }
    }
}
