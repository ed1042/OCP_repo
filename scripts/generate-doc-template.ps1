$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$docsDir = Join-Path $repoRoot 'docs'
$outputPath = Join-Path $docsDir 'OCP_Project_Documentation_Template.docx'

New-Item -ItemType Directory -Path $docsDir -Force | Out-Null

function Escape-Xml {
    param([string]$Text)

    if ($null -eq $Text) {
        return ''
    }

    return [System.Security.SecurityElement]::Escape($Text)
}

function New-ParagraphXml {
    param(
        [string]$Text,
        [string]$Style = 'Normal'
    )

    $escaped = Escape-Xml $Text
    return "<w:p><w:pPr><w:pStyle w:val=`"$Style`"/></w:pPr><w:r><w:t xml:space=`"preserve`">$escaped</w:t></w:r></w:p>"
}

$paragraphs = @(
    (New-ParagraphXml 'OpenShift Project Documentation Template' 'Title')
    (New-ParagraphXml 'Update the placeholder values in this template to create the final project document for this repository.' 'Subtitle')
    (New-ParagraphXml '1. Document Control' 'Heading1')
    (New-ParagraphXml 'Document Title: [Enter project document title]')
    (New-ParagraphXml 'Project Name: [Enter project name]')
    (New-ParagraphXml 'Author: [Enter author or team]')
    (New-ParagraphXml 'Version: [Enter version]')
    (New-ParagraphXml 'Date: [Enter date]')
    (New-ParagraphXml 'Reviewers / Approvers: [Enter names and roles]')
    (New-ParagraphXml '2. Purpose and Scope' 'Heading1')
    (New-ParagraphXml 'Purpose: [Describe why this OpenShift project exists and what business or technical problem it solves.]')
    (New-ParagraphXml 'Scope: [Describe which environments, systems, and teams are in scope. Note what is explicitly out of scope.]')
    (New-ParagraphXml '3. Executive Summary' 'Heading1')
    (New-ParagraphXml 'Provide a short summary of the platform, target outcome, and deployment model.')
    (New-ParagraphXml 'Suggested prompts:' 'Heading2')
    (New-ParagraphXml '- What kind of OpenShift environment is being deployed?')
    (New-ParagraphXml '- What are the main workloads or services this platform will support?')
    (New-ParagraphXml '- What constraints matter most: security, availability, compliance, network isolation, or scale?')
    (New-ParagraphXml '4. Repository Overview' 'Heading1')
    (New-ParagraphXml 'This repository is organized into phased infrastructure-as-code layers:')
    (New-ParagraphXml '- scripts/: pre-flight, apply, and validation scripts for each lifecycle stage')
    (New-ParagraphXml '- cluster-install/: install-config and ignition generation inputs')
    (New-ParagraphXml '- day1/: post-install baseline platform configuration')
    (New-ParagraphXml '- operators/: Day 2 operator manifests and custom resources')
    (New-ParagraphXml '- gitops/: Argo CD AppProject and Application definitions')
    (New-ParagraphXml 'Document any project-specific adjustments to this structure below:')
    (New-ParagraphXml '[Add notes here]')
    (New-ParagraphXml '5. Environment Details' 'Heading1')
    (New-ParagraphXml 'Cluster Name: [Enter cluster name]')
    (New-ParagraphXml 'Environment Type: [Production / Non-Production / DR / Lab]')
    (New-ParagraphXml 'Region / Datacenter: [Enter location]')
    (New-ParagraphXml 'Base Domain: [Enter base domain]')
    (New-ParagraphXml 'Platform / Installer Mode: [IPI / UPI / Bare Metal / Virtualized / Cloud]')
    (New-ParagraphXml 'Network Summary: [Ingress, egress, DNS, load balancer, proxy, VLAN, or subnet notes]')
    (New-ParagraphXml 'FIPS / Proxy / Compliance Notes: [Enter requirements if applicable]')
    (New-ParagraphXml '6. Prerequisites' 'Heading1')
    (New-ParagraphXml 'Document the required inputs before deployment:')
    (New-ParagraphXml '- Access requirements: [OpenShift, cloud, virtualization, DNS, load balancer, registry, Git]')
    (New-ParagraphXml '- Tooling: [openshift-install, oc, kustomize, jq, yq, shell environment, etc.]')
    (New-ParagraphXml '- Secrets and certificates: [Pull secret, SSH keys, identity provider secrets, TLS assets]')
    (New-ParagraphXml '- External dependencies: [Storage, LDAP, firewall rules, image registry, NTP, monitoring, backups]')
    (New-ParagraphXml '7. Deployment Workflow' 'Heading1')
    (New-ParagraphXml 'Recommended execution order for this repository:')
    (New-ParagraphXml '1. scripts/check-infrastructure.sh')
    (New-ParagraphXml '2. scripts/generate-ignition.sh (when using an ignition-based workflow)')
    (New-ParagraphXml '3. Install the cluster with openshift-install')
    (New-ParagraphXml '4. scripts/validate-cluster-install.sh')
    (New-ParagraphXml '5. scripts/apply-day1.sh')
    (New-ParagraphXml '6. scripts/validate-day1.sh')
    (New-ParagraphXml '7. scripts/apply-operators.sh')
    (New-ParagraphXml '8. scripts/validate-operators.sh')
    (New-ParagraphXml '9. scripts/apply-gitops.sh')
    (New-ParagraphXml '10. scripts/validate-gitops.sh')
    (New-ParagraphXml 'After OLM subscriptions are healthy, sync the operators custom resources bootstrap phase as needed.')
    (New-ParagraphXml 'For each step, capture the following:' 'Heading2')
    (New-ParagraphXml '- Owner: [Enter responsible person or team]')
    (New-ParagraphXml '- Inputs: [Enter required files, credentials, and approvals]')
    (New-ParagraphXml '- Command: [Enter exact command used]')
    (New-ParagraphXml '- Expected result: [Enter success criteria]')
    (New-ParagraphXml '- Evidence: [Enter log file, screenshot, or command output reference]')
    (New-ParagraphXml '8. Configuration Details' 'Heading1')
    (New-ParagraphXml 'Cluster Install Configuration' 'Heading2')
    (New-ParagraphXml '[Summarize install-config settings, machine roles, networking, replicas, platform-specific settings, and any example files used such as install-config.fips-proxy.example.yaml.]')
    (New-ParagraphXml 'Day 1 Configuration' 'Heading2')
    (New-ParagraphXml '[Document image registry, storage, identity provider, and any baseline cluster settings applied from the day1 directory.]')
    (New-ParagraphXml 'Operator Configuration' 'Heading2')
    (New-ParagraphXml '[Document which operators are enabled, why they are required, and which namespaces or CRs they create. Cover GitOps, ACM, ACS, NMState, Service Mesh, ODF, OpenShift Virtualization, and any optional bundles used.]')
    (New-ParagraphXml 'GitOps Configuration' 'Heading2')
    (New-ParagraphXml '[Document the Argo CD project, applications, sync model, bootstrap sequence, repositories, and branch strategy.]')
    (New-ParagraphXml '9. Validation and Acceptance' 'Heading1')
    (New-ParagraphXml 'Validation checklist:' 'Heading2')
    (New-ParagraphXml '- Infrastructure checks completed successfully')
    (New-ParagraphXml '- Cluster install validated')
    (New-ParagraphXml '- Day 1 configuration validated')
    (New-ParagraphXml '- Operators installed and healthy')
    (New-ParagraphXml '- GitOps applications synced successfully')
    (New-ParagraphXml '- Post-install smoke tests executed')
    (New-ParagraphXml '- Evidence stored in [Enter location]')
    (New-ParagraphXml 'Acceptance criteria: [Define measurable sign-off criteria.]')
    (New-ParagraphXml '10. Security and Access' 'Heading1')
    (New-ParagraphXml 'Document the authentication model, admin access boundaries, service accounts, secret handling approach, certificate ownership, and audit requirements.')
    (New-ParagraphXml '11. Operations and Support' 'Heading1')
    (New-ParagraphXml 'Operational ownership: [Enter team]')
    (New-ParagraphXml 'Monitoring and alerting: [Enter tooling and ownership]')
    (New-ParagraphXml 'Backup and restore: [Enter backup scope, tools, cadence, and restore expectations]')
    (New-ParagraphXml 'Patch and upgrade strategy: [Enter cadence, prerequisites, and rollback expectations]')
    (New-ParagraphXml 'Known risks and mitigations: [Enter project-specific risks]')
    (New-ParagraphXml '12. Open Issues and Decisions' 'Heading1')
    (New-ParagraphXml '[Track unresolved items, assumptions, approvals, and decisions still needed.]')
    (New-ParagraphXml '13. Appendix' 'Heading1')
    (New-ParagraphXml 'Reference files:' 'Heading2')
    (New-ParagraphXml '- README.md')
    (New-ParagraphXml '- cluster-install/install-config.yaml')
    (New-ParagraphXml '- cluster-install/ignition/README.md')
    (New-ParagraphXml '- day1/kustomization.yaml')
    (New-ParagraphXml '- operators/kustomization.yaml')
    (New-ParagraphXml '- gitops/kustomization.yaml')
)

$documentXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:wpc="http://schemas.microsoft.com/office/word/2010/wordprocessingCanvas"
 xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006"
 xmlns:o="urn:schemas-microsoft-com:office:office"
 xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"
 xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math"
 xmlns:v="urn:schemas-microsoft-com:vml"
 xmlns:wp14="http://schemas.microsoft.com/office/word/2010/wordprocessingDrawing"
 xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing"
 xmlns:w10="urn:schemas-microsoft-com:office:word"
 xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
 xmlns:w14="http://schemas.microsoft.com/office/word/2010/wordml"
 xmlns:wpg="http://schemas.microsoft.com/office/word/2010/wordprocessingGroup"
 xmlns:wpi="http://schemas.microsoft.com/office/word/2010/wordprocessingInk"
 xmlns:wne="http://schemas.microsoft.com/office/2006/wordml"
 xmlns:wps="http://schemas.microsoft.com/office/word/2010/wordprocessingShape"
 mc:Ignorable="w14 wp14">
  <w:body>
    $($paragraphs -join "`n    ")
    <w:sectPr>
      <w:pgSz w:w="12240" w:h="15840"/>
      <w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440" w:header="720" w:footer="720" w:gutter="0"/>
    </w:sectPr>
  </w:body>
</w:document>
"@

$stylesXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:docDefaults>
    <w:rPrDefault>
      <w:rPr>
        <w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:eastAsia="Calibri" w:cs="Calibri"/>
        <w:sz w:val="22"/>
        <w:szCs w:val="22"/>
      </w:rPr>
    </w:rPrDefault>
  </w:docDefaults>
  <w:style w:type="paragraph" w:default="1" w:styleId="Normal">
    <w:name w:val="Normal"/>
    <w:qFormat/>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Title">
    <w:name w:val="Title"/>
    <w:basedOn w:val="Normal"/>
    <w:next w:val="Normal"/>
    <w:qFormat/>
    <w:rPr>
      <w:b/>
      <w:sz w:val="32"/>
      <w:szCs w:val="32"/>
    </w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Subtitle">
    <w:name w:val="Subtitle"/>
    <w:basedOn w:val="Normal"/>
    <w:next w:val="Normal"/>
    <w:qFormat/>
    <w:rPr>
      <w:i/>
      <w:color w:val="666666"/>
    </w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Heading1">
    <w:name w:val="heading 1"/>
    <w:basedOn w:val="Normal"/>
    <w:next w:val="Normal"/>
    <w:uiPriority w:val="9"/>
    <w:qFormat/>
    <w:rPr>
      <w:b/>
      <w:sz w:val="28"/>
      <w:szCs w:val="28"/>
    </w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Heading2">
    <w:name w:val="heading 2"/>
    <w:basedOn w:val="Normal"/>
    <w:next w:val="Normal"/>
    <w:uiPriority w:val="9"/>
    <w:qFormat/>
    <w:rPr>
      <w:b/>
      <w:sz w:val="24"/>
      <w:szCs w:val="24"/>
    </w:rPr>
  </w:style>
</w:styles>
"@

$contentTypesXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
  <Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>
  <Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>
  <Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>
</Types>
"@

$rootRelsXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>
</Relationships>
"@

$documentRelsXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>
"@

$now = (Get-Date).ToUniversalTime().ToString('s') + 'Z'

$coreXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties"
 xmlns:dc="http://purl.org/dc/elements/1.1/"
 xmlns:dcterms="http://purl.org/dc/terms/"
 xmlns:dcmitype="http://purl.org/dc/dcmitype/"
 xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <dc:title>OpenShift Project Documentation Template</dc:title>
  <dc:creator>Codex</dc:creator>
  <cp:lastModifiedBy>Codex</cp:lastModifiedBy>
  <dcterms:created xsi:type="dcterms:W3CDTF">$now</dcterms:created>
  <dcterms:modified xsi:type="dcterms:W3CDTF">$now</dcterms:modified>
</cp:coreProperties>
"@

$appXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties"
 xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes">
  <Application>Microsoft Office Word</Application>
</Properties>
"@

Add-Type -AssemblyName System.IO.Compression.FileSystem

if (Test-Path $outputPath) {
    Remove-Item -LiteralPath $outputPath -Force
}

$zip = [System.IO.Compression.ZipFile]::Open($outputPath, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    $entries = @(
        @{ Path = '[Content_Types].xml'; Content = $contentTypesXml }
        @{ Path = '_rels/.rels'; Content = $rootRelsXml }
        @{ Path = 'docProps/core.xml'; Content = $coreXml }
        @{ Path = 'docProps/app.xml'; Content = $appXml }
        @{ Path = 'word/document.xml'; Content = $documentXml }
        @{ Path = 'word/styles.xml'; Content = $stylesXml }
        @{ Path = 'word/_rels/document.xml.rels'; Content = $documentRelsXml }
    )

    foreach ($entrySpec in $entries) {
        $entry = $zip.CreateEntry($entrySpec.Path)
        $writer = [System.IO.StreamWriter]::new($entry.Open(), [System.Text.UTF8Encoding]::new($false))
        try {
            $writer.Write($entrySpec.Content)
        }
        finally {
            $writer.Dispose()
        }
    }
}
finally {
    $zip.Dispose()
}

Write-Host "Created $outputPath"
