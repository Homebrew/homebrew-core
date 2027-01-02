class DotnetAT10 < Formula
  desc ".NET Core"
  homepage "https://dotnet.microsoft.com/"
  # Source-build tag announced at https://github.com/dotnet/source-build/discussions
  url "https://github.com/dotnet/dotnet/releases/download/v10.0.405/release.json"
  sha256 "3b0d0733c53ac2c95cf5ffeea39c776c54f4c26e9c1ab1d450ab1ac516b908fd"
  license "MIT"
  revision 1
  compatibility_version 1

  livecheck do
    url "https://builds.dotnet.microsoft.com/dotnet/release-metadata/10.0/releases.json"
    strategy :json do |json|
      json["latest-sdk"]
    end
  end

  bottle do
    manifest_sha256 "5ccaa8d4aed95477d1c1a08dc38ebc03a9d1e70bf4efa2b7b6bcfaaf1018c254"
    sha256 cellar: :any, arm64_golden_gate: "487178b3739a35ed7bc24416c19cd4a0b7c88b25e3baea75de429209fa135ef6"
    sha256 cellar: :any, arm64_tahoe:       "cbb550c7b96ef7713c4b8d13621824b6e6a3803b3f3cc0d50701accd8a43c18d"
    sha256 cellar: :any, arm64_sequoia:     "f01d6c9fbffdbeab851e84ca749b04fee8b0fd72228f7409489fabf1e4b8cced"
    sha256 cellar: :any, arm64_linux:       "28f74fe7a82946c22ef811408cfc69606650a9feb5380ced596a56a292fe8819"
    sha256 cellar: :any, x86_64_linux:      "585497089a7eb6b0348c212186f6282855000c1706467f7390648bdd8fb35bdf"
  end

  keg_only :versioned_formula

  # https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core#lifecycle
  deprecate! date: "2028-11-14", because: :unsupported
  disable! date: "2029-11-14", because: :unsupported

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rapidjson" => :build
  depends_on "brotli"
  depends_on "icu4c@79"
  depends_on "openssl@4"

  uses_from_macos "cpio" => :build
  uses_from_macos "python" => :build
  uses_from_macos "krb5"

  on_macos do
    depends_on "bash" => :build
    depends_on "grep" => :build # grep: invalid option -- P
  end

  on_linux do
    depends_on "libunwind"
    depends_on "lttng-ust"
    depends_on "zlib-ng-compat"

    on_intel do
      depends_on "llvm" => :build

      fails_with :gcc do
        cause "Illegal instruction when running crossgen2"
      end
    end
  end

  resource "src" do
    url "https://github.com/dotnet/dotnet/archive/refs/tags/v10.0.405.tar.gz"
    sha256 "d5dfaa02c1b55af6ef5be5d19c46499cb76dbb721fbaa9d76527cb46e0640fe9"

    livecheck do
      formula :parent
    end
  end

  resource "1xx" do
    url "https://github.com/dotnet/dotnet/archive/refs/tags/v10.0.116.tar.gz"
    sha256 "bca3b081fa323619f9a567e1f4152e775c370d2f3204a43846e3ee75e39d5910"

    livecheck do
      url "https://builds.dotnet.microsoft.com/dotnet/release-metadata/10.0/releases.json"
      regex(/^v?(10\.0\.1\d\d)$/i)
      strategy :json do |json, regex|
        latest_release = json["releases"]&.find { |release| release["release-version"] == json["latest-release"] }
        next if latest_release.blank?

        latest_release["sdks"]&.filter_map do |sdk|
          sdk["version"]&.[](regex, 1)
        end
      end
    end

    # Avoid OpenSSL APIs missing from the shim with OpenSSL 4.1
    patch do
      file "Patches/dotnet/openssl-4.1-ocsp-bio.patch"
      directory "src/runtime"
      type :backport
      resolves "https://github.com/dotnet/runtime/pull/136435"
    end
  end

  resource "1xx-manifest" do
    url "https://github.com/dotnet/dotnet/releases/download/v10.0.116/release.json"
    sha256 "4c40a030d3a614ea72c49cf9ecbfbe14f7cde582cbeb10aa870378659b07a2ea"

    livecheck do
      url "https://builds.dotnet.microsoft.com/dotnet/release-metadata/10.0/releases.json"
      regex(/^v?(10\.0\.1\d\d)$/i)
      strategy :json do |json, regex|
        latest_release = json["releases"]&.find { |release| release["release-version"] == json["latest-release"] }
        next if latest_release.blank?

        latest_release["sdks"]&.filter_map do |sdk|
          sdk["version"]&.[](regex, 1)
        end
      end
    end
  end

  resource "docfx", :test do
    url "https://github.com/dotnet/docfx/archive/refs/tags/v2.82.0.tar.gz"
    sha256 "e7aa596c5fc0b5918cda1f427e6559e17aa2d3aa2e5d24af282011d0621ebef7"

    livecheck do
      url "https://formulae.brew.sh/api/formula/docfx.json"
      strategy :json do |json|
        json.dig("versions", "stable")
      end
    end
  end

  # Bootstrap build downloads upstream .NET to build .NET
  # Test verifies `dotnet restore` which downloads dependencies
  allow_network_access! [:build, :test]

  # Perform "1xx" or "2xx/3xx/4xx" Band Bootstrap. Skipping stage 2 as didn't work via documented steps
  # https://github.com/dotnet/source-build/blob/main/Documentation/feature-band-source-building.md
  def bootstrap_build(with_shared_components: nil)
    args = %w[
      --clean-while-building
      --release-manifest release.json
      --source-only
      --with-system-libs all
    ]
    args += ["--with-shared-components", with_shared_components] if with_shared_components
    on_linux do
      args << "-p:PortableBuild=true"
    end

    # FIXME: Workaround for brew sandbox. Consider allowing '/tmp/MSBuild\d+'
    on_macos do
      inreplace Dir["src/msbuild/src/{Shared,Framework/BackEnd}/NamedPipeUtil.cs"],
                'Path.Combine("/tmp", pipeName)',
                'Path.Combine(Path.GetTempPath().Length < 38 ? Path.GetTempPath() : "/tmp", pipeName)'
      # `prep-source-build.sh` runs binary detection with the prebuilt SDK, so patch its MSBuild first
      system "./prep-source-build.sh", "--no-binary-removal"
      # Avoid worker nodes, which the unpatched bootstrap MSBuild cannot reach
      system ".dotnet/dotnet", "build", "src/msbuild/src/MSBuild/MSBuild.csproj", "--configuration", "Release",
             "-maxcpucount:1"
      # Replace the bootstrap SDK's MSBuild with the patched one
      cp Dir["src/msbuild/artifacts/bin/MSBuild/Release/net*/{MSBuild,Microsoft.Build*}.dll"],
         Dir[".dotnet/sdk/*"].first
      # `build.sh` builds MSBuild again into the same directory
      rm_r "src/msbuild/artifacts"
    end
    system "./prep-source-build.sh"
    system "./build.sh", *args
    buildpath.install "artifacts/assets/Release"
  end

  def install
    # Make sure CoreCLR builds with our compiler shims
    ENV["CLR_CC"] = which(ENV.cc)
    ENV["CLR_CXX"] = which(ENV.cxx)
    ENV["DOTNET_CLI_TELEMETRY_OPTOUT"] = "1"

    if OS.mac?
      # Need GNU grep (Perl regexp support) to use release manifest rather than git repo
      ENV.prepend_path "PATH", formula_opt_libexec("grep")/"gnubin"

      # Avoid mixing CLT and Xcode.app when building CoreCLR component which can
      # cause undefined symbols, e.g. __swift_FORCE_LOAD_$_swift_Builtin_float
      ENV["SDKROOT"] = MacOS.sdk_for_formula(self).path
    else
      ENV.append_path "LD_LIBRARY_PATH", dep("icu4c").opt_lib
    end

    odie "Update 1xx and/or 1xx-manifest resource!" if resource("1xx").version != resource("1xx-manifest").version
    (buildpath/"dotnet").install resource("1xx"), resource("1xx-manifest")

    release = JSON.parse(File.read("release.json"))["release"]
    release_1xx = JSON.parse(File.read("dotnet/release.json"))["release"]
    odie "1xx resource uses .NET Runtime #{release_1xx} but was expecting #{release}!" if release != release_1xx

    cd "dotnet" do
      # Skip installer build on macOS - prevents CreatePkg target errors
      # See: https://github.com/dotnet/runtime/issues/122832
      if OS.mac?
        inreplace ["src/aspnetcore/Directory.Build.props", "src/runtime/Directory.Build.props"],
                  "</Project>",
                  "<PropertyGroup>\n    <SkipInstallerBuild>true</SkipInstallerBuild>\n  </PropertyGroup>\n</Project>"
      end

      bootstrap_build
    end

    mkdir "1xx-artifacts"
    system "tar", "-ozxvf", Dir["Release/Private.SourceBuilt.Artifacts.*.tar.gz"].first, "-C", "1xx-artifacts"
    rm_r(["Release", "dotnet"])
    (buildpath/"dotnet").install resource("src"), "release.json"

    cd "dotnet" do
      bootstrap_build with_shared_components: buildpath/"1xx-artifacts"
    end

    libexec.mkpath
    tarball = buildpath.glob("Release/dotnet-sdk-*.tar.gz").first
    system "tar", "--extract", "--file", tarball, "--directory", libexec

    if OS.linux?
      # Source-only builds default `KeepNativeSymbols` to true, so the native
      # binaries keep their DWARF. That leaves build paths in the binaries and
      # adds hundreds of MB to the x86_64 bottle. Upstream asks packagers to
      # strip downstream rather than flip that switch, see
      # https://github.com/dotnet/source-build/blob/main/Documentation/debugging-support.md
      # `--strip-debug` keeps `.symtab`, so native frames still symbolise, and
      # unlike an `--only-keep-debug` split it leaves no `.dbg` files behind.
      native_binaries = libexec.glob("**/*").select { |path| path.file? && path.elf? }
      system "strip", "--strip-debug", "--preserve-dates", *native_binaries
    end

    doc.install libexec.glob("*.txt")
    (bin/"dotnet").write_env_script libexec/"dotnet", DOTNET_ROOT: libexec

    bash_completion.install "dotnet/src/sdk/scripts/register-completions.bash" => "dotnet"
    zsh_completion.install "dotnet/src/sdk/scripts/register-completions.zsh" => "_dotnet"
    man1.install Utils::Gzip.compress(*buildpath.glob("dotnet/src/sdk/documentation/manpages/sdk/*.1"))
    man7.install Utils::Gzip.compress(*buildpath.glob("dotnet/src/sdk/documentation/manpages/sdk/*.7"))
  end

  def caveats
    <<~CAVEATS
      For other software to find dotnet you may need to set:
        export DOTNET_ROOT="#{opt_libexec}"
    CAVEATS
  end

  test do
    ENV["XDG_RUNTIME_DIR"] = testpath

    assert_match version.to_s, shell_output("#{bin}/dotnet --version")

    target_framework = "net#{version.major_minor}"

    (testpath/"test.cs").write <<~CS
      using System;

      namespace Homebrew
      {
        public class Dotnet
        {
          public static void Main(string[] args)
          {
            var joined = String.Join(",", args);
            Console.WriteLine(joined);
          }
        }
      }
    CS

    (testpath/"test.csproj").write <<~XML
      <Project Sdk="Microsoft.NET.Sdk">
        <PropertyGroup>
          <OutputType>Exe</OutputType>
          <TargetFrameworks>#{target_framework}</TargetFrameworks>
          <PlatformTarget>AnyCPU</PlatformTarget>
          <RootNamespace>Homebrew</RootNamespace>
          <PackageId>Homebrew.Dotnet</PackageId>
          <Title>Homebrew.Dotnet</Title>
          <Product>$(AssemblyName)</Product>
          <EnableDefaultCompileItems>false</EnableDefaultCompileItems>
        </PropertyGroup>
        <ItemGroup>
          <Compile Include="test.cs" />
        </ItemGroup>
      </Project>
    XML

    system bin/"dotnet", "build", "--framework", target_framework, "--output", testpath, testpath/"test.csproj"
    output = shell_output("#{bin}/dotnet run --framework #{target_framework} #{testpath}/test.dll a b c")
    assert_equal "#{testpath}/test.dll,a,b,c\n", output

    # Test to avoid uploading broken bottle, see https://github.com/Homebrew/homebrew-core/issues/197546
    resource("docfx").stage do
      system bin/"dotnet", "restore", "src/docfx", "--disable-build-servers", "--no-cache",
                                                   "-p:TargetFrameworks=net#{version.major_minor}"
    end
  end
end
