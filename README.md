# Azure Export (Import)

Resources for regular export and eventually import of Azure resources

## References

Export

* [Use Azure portal to export a template](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/export-template-portal)
* [Use Azure CLI to export a template](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/export-template-cli)

```shell
az group export --name demoGroup > exportedtemplate.json
storageAccountID=$(az resource show --resource-group demoGroup --name demostg --resource-type Microsoft.Storage/storageAccounts --query id --output tsv)
az group export --resource-group demoGroup --resource-ids $storageAccountID
az group export --resource-group <resource-group-name> --resource-ids $storageAccountID1 $storageAccountID2
az deployment group export --resource-group demoGroup --name demoDeployment > demoDeployment.json
```

* [Use Azure portal to export a Bicep file](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/export-bicep-portal) (Option available since ~Mar 2025)
* [A tool to bring existing Azure resources under Terraform's management](https://github.com/Azure/aztfexport) (golang), [Exporting Azure Resources into Terraform with aztfexport, Jan 2024](https://blog.hungovercoders.com/datagriff/2024/01/07/azure-terraform-export.html)

```shell
aztfexport config set telemetry_enabled false
aztfexport resource [option] <resource id>
aztfexport resource-group [option] <resource group name>
aztfexport query [option] <ARG where predicate>
```

* [Manages, configures, extracts and monitors Microsoft 365 tenant configurations - Powershell](https://github.com/microsoft/Microsoft365DSC), <https://microsoft365dsc.com/user-guide/get-started/integrating-with-azure-devops/>, <https://github.com/ykuijs/M365DSC_CICD/>, [Pipeline which takes DSC snapshots #37](https://github.com/ykuijs/M365DSC_CICD/issues/37)  (Windows Powershell only, Az and Microsoft.Graph modules do not support Powershell Core but usable in ADO pipeline)

Import

* [How to use Azure Resource Manager (ARM) deployment templates with Azure CLI](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deploy-cli)
* [Deploy resources with ARM templates and Python](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/deploy-python)

Comparison

* [Python code for azure-arm-compare ARM template comparison tool](https://github.com/Philcartmell/azure-arm-compare)

Lint/Validation

* [Use Bicep linter](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/linter)
* [Use ARM template test toolkit](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/test-toolkit), [Linting Bicep Codes in DevOps Pipeline - ARM TTK, Oct 2020](https://techcommunity.microsoft.com/blog/appsonazureblog/linting-bicep-codes-in-devops-pipeline---arm-ttk/1718204)
* [Validate infrastructure as code (IaC) and objects using PowerShell rules.](https://github.com/microsoft/PSRule), [PsRule: Introduction to Infrastructure As Code (IAC) Testing, Aug 2022](https://techcommunity.microsoft.com/blog/itopstalkblog/psrule-introduction-to-infrastructure-as-code-iac-testing/3580746)
* ARM [Template scanner for security misconfiguration and best practices](https://github.com/Azure/template-analyzer)

Roles

* [List Azure role assignments using Azure CLI](https://learn.microsoft.com/en-us/azure/role-based-access-control/role-assignments-list-cli)
* [Export all Azure role assignments using Azure Resource Graph, Aug 2024](https://www.jasonfritts.me/2024/08/22/export-all-azure-role-assignments-using-azure-resource-graph/)
* [PowerShell script leveraging Microsoft Graph to retrieve and export user and group role assignments for Azure AD enterprise applications, featuring interactive paging, error handling, and file exports for PowerShell Core 7.5+.](https://github.com/rkemery-msft/graph-enterprise-app-role-assignments)
* [Reporting on Entra ID directory role assignments (including PIM), Feb 2024](https://michev.info/blog/post/5958/reporting-on-entra-id-directory-role-assignments-including-pim), <https://github.com/michevnew/PowerShell/blob/master/AADRolesInventory-Graph.ps1>
* [EasyPIM let you manage PIM Azure Resource, Entra Role and Groups settings and assignments with simplicity](https://github.com/kayasax/EasyPIM)
* [Generate a report about assigned Azure Active Directory roles, Mar 2020](https://tech.nicolonsky.ch/report-assigned-azure-ad-roles/), <https://github.com/nicolonsky/Techblog/blob/master/New-AzureADDirectoryRoleReport/New-AzureADDirectoryRoleReport.ps1>
* [Azure RBAC Controller  Manage Azure RBAC role assignments as code using Terraform, with automated drift detection via GitHub Actions.](https://github.com/humanascode/azure-rbac-controller)

Activity log

* [Queries for the AzureActivity table](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/queries/azureactivity)
* [az monitor activity-log](https://learn.microsoft.com/en-us/cli/azure/monitor/activity-log?view=azure-cli-latest#az_monitor_activity_log_list)
* [Activity log in Azure Monitor](https://github.com/MicrosoftDocs/azure-monitor-docs/blob/main/articles/azure-monitor/platform/activity-log.md)
* [How to use change history in Azure Monitor Workbooks, Aug 2023](https://andrewmatveychuk.com/how-to-use-change-history-in-azure-monitor-workbooks) with azure resource graph explorer `resourcechanges`, [Azure Resource - Change Analysis, Oct 2024](https://luke.geek.nz/azure/change-analysis/)

Sentinel

* [Deploying and Managing Microsoft Sentinel as Code, Jan 2020](https://techcommunity.microsoft.com/blog/microsoftsentinelblog/deploying-and-managing-microsoft-sentinel-as-code/1131928)
* [Automating Microsoft Sentinel Deployment with Azure DevOps CI/CD, Mar 2025](https://sentinel.blog/automating-microsoft-sentinel-deployment/) (bicep), <https://github.com/noodlemctwoodle/Sentinel-As-Code?ref=sentinel.blog>
* [Manage Security Content As Code With Microsoft Sentinel, Mar 2025](https://charbelnemnom.com/manage-security-content-code-microsoft-sentinel/) (bicep+ARM)

ADO Pipeline

* [AzureCLI@2 - Azure CLI v2 task](https://learn.microsoft.com/en-us/azure/devops/pipelines/tasks/reference/azure-cli-v2?view=azure-pipelines)
* [Azure DevOps: using DefaultAzureCredential in an Azure Pipeline with AzureCLI@2, Jul 2025](https://johnnyreilly.com/azure-devops-with-defaultazurecredential)
