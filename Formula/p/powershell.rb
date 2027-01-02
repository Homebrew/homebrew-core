class Powershell < Formula
  desc "Command-line shell and scripting language"
  homepage "https://github.com/PowerShell/PowerShell"
  url "https://github.com/PowerShell/PowerShell.git",
      tag:      "v7.7.1",
      revision: "abbce1456961d285e94183bc2e0a243a5cf3fa79"
  license "MIT"
  revision 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "259639f9232dea534609d0c89ab7308cadc7403ddfc47be5448e2b1930d2af1e"
    sha256 cellar: :any, arm64_golden_gate: "096d259959b930ae76a96e3c447d5e16a6e2ab0a6a73c9106e29715c61d20eca"
    sha256 cellar: :any, arm64_tahoe:       "fa696d7fd049f1a13262ee766425ad93ad9adcb113eb6d7d6e90dc1cb37009be"
    sha256 cellar: :any, arm64_sequoia:     "012b5aaf760e2e268dceab410e0aa53ade8569c179d969be96270fb1f2cba274"
    sha256 cellar: :any, arm64_linux:       "8b9e95139956aaa28591a689de405f2f2aac20df23424d061bd6ae0458cbab53"
    sha256 cellar: :any, x86_64_linux:      "dd75d762e44fceb8a349bee7f4a5d9f4d0c132d00e61dec59559b068844a2da5"
  end

  depends_on "dotnet"

  # Fix build: `dotnet restore` fails with NU1902 because NuGet flags
  # System.Net.Http.WinHttpHandler 11.0.0. Backport the 11.0.1 bump from
  # https://github.com/PowerShell/PowerShell/commit/7875353be05ac2f6538c0283b017a6e801cb7e6f
  # Remove in v7.7.2: https://github.com/PowerShell/PowerShell/issues/28637
  # No `resolves` because GHSA-8965-ccpx-x224 only affects Windows.
  patch do
    file "Patches/powershell/GHSA-8965-ccpx-x224.patch"
    type :backport
  end

  deny_network_access!

  def fetch
    dotnet = dep("dotnet").to_formula
    ENV["DOTNET_CLI_TELEMETRY_OPTOUT"] = "1"
    ENV["DOTNET_CLI_HOME"] = buildpath
    ENV["XDG_RUNTIME_DIR"] = buildpath
    ENV["NUGET_PACKAGES"] = buildpath/".nuget/packages"
    ENV["DOTNET_ROOT"] = dotnet.opt_libexec
    inreplace "global.json", /"version": "\d.*"/, "\"version\": \"#{dotnet.version}\""

    dotnet_sources = [
      "--source", "https://api.nuget.org/v3/index.json"
    ]

    dotnet_restore_flags = %w[
      --disable-build-servers
      --use-current-runtime
      --nologo
      --property:PublishReadyToRun=true
      --property:WarningsNotAsErrors=NU1903
    ]

    system "dotnet", "restore", "PowerShell.sln", *dotnet_restore_flags, *dotnet_sources
    %w[
      src/ResGen/ResGen.csproj
      src/TypeCatalogGen/TypeCatalogGen.csproj
      src/powershell-unix/powershell-unix.csproj
      src/Modules/PSGalleryModules.csproj
    ].each do |project|
      system "dotnet", "restore", project, *dotnet_restore_flags
    end
  end

  def install
    dotnet = dep("dotnet").to_formula
    ENV["DOTNET_CLI_TELEMETRY_OPTOUT"] = "1"
    ENV["DOTNET_CLI_HOME"] = buildpath
    ENV["XDG_RUNTIME_DIR"] = buildpath
    ENV["NUGET_PACKAGES"] = buildpath/".nuget/packages"
    ENV["DOTNET_ROOT"] = dotnet.opt_libexec

    target_framework = "net#{dotnet.version.major_minor}"
    dotnet_flags = %W[
      --configuration Release
      --framework #{target_framework}
      --no-restore
    ]
    dotnet_publish_flags = dotnet_flags + %W[
      --disable-build-servers
      --nologo
      --no-self-contained
      --use-current-runtime
      --property:PublishReadyToRun=true
      --property:GenerateFullPaths=true
      --property:ErrorOnDuplicatePublishOutputFiles=false
      --property:IsWindows=false
      --property:ReleaseTag=#{version}
      --property:WarningsNotAsErrors=NU1903
    ]

    cd "src/ResGen" do
      # Adding framework option to force out version
      system "dotnet", "run", *dotnet_flags
    end

    # Build the dummy project https://github.com/PowerShell/PowerShell/blob/v7.5.4/build.psm1#L2572-L2589
    inc_file = "powershell.inc"
    dotnet_msbuild_flags = %W[
      -t:_GetDependencies
      -property:DesignTimeBuild=true;_DependencyFile=#{buildpath}/src/TypeCatalogGen/#{inc_file}
      -nologo
      -p:WarningsNotAsErrors=NU1903
    ]
    target_file = buildpath/"src/Microsoft.PowerShell.SDK/obj/Microsoft.PowerShell.SDK.csproj.TypeCatalog.targets"
    target_file.dirname.mkpath
    target_file.write <<~XML
      <Project>
          <Target Name="_GetDependencies"
                  DependsOnTargets="ResolveAssemblyReferencesDesignTime">
              <ItemGroup>
                  <_RefAssemblyPath Include="%(_ReferencesFromRAR.OriginalItemSpec)%3B" Condition=" '%(_ReferencesFromRAR.NuGetPackageId)' != 'Microsoft.Management.Infrastructure' "/>
              </ItemGroup>
              <WriteLinesToFile File="$(_DependencyFile)" Lines="@(_RefAssemblyPath)" Overwrite="true" />
          </Target>
      </Project>
    XML

    system "dotnet", "msbuild",
           "src/Microsoft.PowerShell.SDK/Microsoft.PowerShell.SDK.csproj", *dotnet_msbuild_flags

    cd "src/TypeCatalogGen" do
      system "dotnet", "run", *dotnet_flags,
             "../System.Management.Automation/CoreCLR/CorePsTypeCatalog.cs", inc_file
    end

    system "dotnet", "publish", "src/powershell-unix/powershell-unix.csproj", *dotnet_publish_flags

    # Dotnet RIDs use "x64" for Intel.
    os = OS.mac? ? "osx" : "linux"
    arch = Hardware::CPU.intel? ? "x64" : "arm64"
    runtime = "#{os}-#{arch}"
    publish_path = buildpath/"src/powershell-unix/bin/Release/#{target_framework}/#{runtime}/publish"

    module_copy_script = buildpath/"homebrew-copy-psgallery-modules.ps1"
    module_copy_script.write <<~PS1
      $ErrorActionPreference = 'Stop'
      Import-Module '#{buildpath}/build.psm1' -Force
      Copy-PSGalleryModules -CsProjPath '#{buildpath}/src/Modules/PSGalleryModules.csproj' -Destination '#{publish_path}/Modules' -Force
    PS1

    # Hardcode the environment object as we dont have brew command. See https://github.com/PowerShell/PowerShell/blob/v7.5.4/build.psm1#L124-L224
    mock_environment = <<~PS1
      $environment = [PSCustomObject]@{
        IsWindows = $false
        IsLinux = "$#{OS.linux?}"
        IsMacOS = "$#{OS.mac?}"
      }
    PS1

    inreplace "build.psm1", /^\$environment = Get-EnvironmentInformation$/, mock_environment.chomp
    system publish_path/"pwsh", "-NoLogo", "-NoProfile", "-File", module_copy_script

    # See https://github.com/PowerShell/PowerShell/blob/v7.5.4/build.psm1#L3804
    diasym_suffix = runtime.end_with?("-x64") ? "amd64" : "arm64"
    diasym_file = "microsoft.diasymreader.native.#{diasym_suffix}.dll"
    deps_path = publish_path/"pwsh.deps.json"
    deps_json = JSON.parse(deps_path.read)
    target = ".NETCoreApp,Version=v#{dotnet.version.major_minor}/#{runtime}"

    # Find the runtime pack for the specified target framework
    pack = deps_json.dig("targets", target)&.keys&.find do |k|
      k.start_with?("runtimepack.Microsoft.NETCore.App.Runtime")
    end
    deps_json.dig("targets", target, pack, "native")&.delete(diasym_file)

    # Replace place the dependency file with the clean one
    rm deps_path
    deps_path.write(JSON.pretty_generate(deps_json))
    rm publish_path/diasym_file, force: true

    libexec.install publish_path.glob("*")

    (libexec/"ref").mkpath

    ln_s dotnet.opt_libexec.glob("packs/Microsoft.NETCore.App.Ref/*/ref/#{target_framework}").first.glob("*"),
         libexec/"ref"

    (bin/"pwsh").write_env_script libexec/"pwsh",
                                  DOTNET_ROOT: dotnet.opt_libexec

    man1.install buildpath/"assets/manpage/pwsh.1"
    deuniversalize_machos libexec/"libpsl-native.dylib" if OS.mac?
  end

  test do
    version_output = shell_output("#{bin}/pwsh -NoLogo -NoProfile -c '$PSVersionTable.PSVersion.ToString()'").chomp
    pwsh_version_output = shell_output("#{bin}/pwsh -Version")
    assert_equal version.to_s, version_output
    assert_match version_output, pwsh_version_output

    pipeline_output = shell_output("#{bin}/pwsh -NoLogo -NoProfile -c '(6..7 | Measure-Object -Sum).Sum'").chomp
    assert_equal "13", pipeline_output

    local_module = testpath/"HomebrewDemo.psm1"

    local_module.write <<~PS1
      function Get-HomebrewDemo {
        $PSHOME
      }
      Export-ModuleMember -Function Get-HomebrewDemo
    PS1

    local_module_output = shell_output(
      "#{bin}/pwsh -NoLogo -NoProfile -c 'Import-Module \"#{local_module}\"; Get-HomebrewDemo'",
    ).chomp

    assert_equal libexec.to_s, local_module_output

    module_cmd = "Import-Module PowerShellGet; [bool](Get-Command Install-Module)"
    module_output = shell_output("#{bin}/pwsh -NoLogo -NoProfile -c '#{module_cmd}' 2>&1")

    # If this produces an error try compiling powershell from source and increment revision
    refute_match(/InternalWebProxy/, module_output,
                                     "Probably newer .NET runtime version than last build. Try recompiling")
    module_output = module_output.lines.last.chomp
    assert_equal "True", module_output
  end
end
