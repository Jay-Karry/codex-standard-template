 param(
     [Parameter(Mandatory)]
     [string]$Name,

     [Parameter(Mandatory)]
     [ValidateSet("web", "api", "tool", "ai", "exp", "docs")]
     [string]$Type
 )

 $root = "C:\Users\Administrator\Workspace"
 $projectPath = Join-Path $root "$Type-$Name"

 New-Item -ItemType Directory -Path $projectPath -Force | Out-Null
 New-Item -ItemType Directory -Path "$projectPath\.codex" | Out-Null

 # AGENTS.md
 @"
 # $Type-$Name 椤圭洰绾﹀畾

 ## 鎶€鏈爤

 - 璇█/妗嗘灦锛? - 鍖呯鐞嗗櫒锛? - 娴嬭瘯妗嗘灦锛?
 ## 浠ｇ爜瑙勮寖

 - 缂╄繘锛? - 鍛藉悕椋庢牸锛? - 鏂囦欢缁勭粐鏂瑰紡锛?
 ## 甯哥敤鍛戒护

 ```bash
 # 瀹夎渚濊禆
 
 # 寮€鍙戝惎鍔? 
 # 杩愯娴嬭瘯
 
 # 鏋勫缓
 ```

 ## 鐗规畩绾﹀畾

 - 绂佹鍋氱殑浜嬶細
 - 蹇呴』鍋氱殑浜嬶細
"@ | Set-Content -Path "$projectPath\AGENTS.md" -Encoding UTF8

 # CLAUDE.md
 @"
 # $Type-$Name 椤圭洰涓婁笅鏂?
 ## 椤圭洰鐩爣

 <!-- 涓€鍙ヨ瘽鎻忚堪杩欎釜椤圭洰瑕佽В鍐充粈涔堥棶棰?-->

 ## 鏋舵瀯鍐崇瓥

 <!-- 鍏抽敭鎶€鏈€夊瀷鍜屽師鍥?-->

 ## 宸ヤ綔娴?
 <!-- 寮€鍙戙€佹祴璇曘€侀儴缃茬殑娴佺▼ -->
"@ | Set-Content -Path "$projectPath\CLAUDE.md" -Encoding UTF8

 # README.md
 "# $Type-$Name

 <!-- 椤圭洰绠€浠?-->
 " | Set-Content -Path "$projectPath\README.md" -Encoding UTF8

 # .codex/config.toml
 @"
 [codex]
 project_type = "$Type"
 workspace_root = "C:\\Users\\Administrator\\Workspace"
"@ | Set-Content -Path "$projectPath\.codex\config.toml" -Encoding UTF8

 # .codex/requirements.toml
 @"
 [dependencies]
 # 椤圭洰鍏抽敭渚濊禆璇存槑

 [constraints]
 # 鐜銆佺増鏈€佺瓥鐣ョ害鏉? "@ | Set-Content -Path "$projectPath\.codex\requirements.toml" -Encoding UTF8

 # .gitignore
 @"
 node_modules/
 dist/
 build/
 .env
 .env.local
 .codex/attachments/
 *.log
"@ | Set-Content -Path "$projectPath\.gitignore" -Encoding UTF8

 Write-Host "Created project: $projectPath" -ForegroundColor Green
 Write-Host "Next: cd $projectPath && codex -C $projectPath" -ForegroundColor Cyan
