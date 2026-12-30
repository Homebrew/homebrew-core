class Cdxgen < Formula
  desc "Creates CycloneDX Software Bill-of-Materials (SBOM) for projects"
  homepage "https://github.com/cdxgen/cdxgen"
  url "https://registry.npmjs.org/@cdxgen/cdxgen/-/cdxgen-13.12.0.tgz"
  sha256 "524d7502ac9c3eca18063073deec6761c4d06082ce75323fc85cb01fc51bbedf"
  license "Apache-2.0"
  revision 1

  bottle do
    manifest_sha256 "b7d78489fbf0f1770a47194446aa14f0148be6e3b4f8f203dca071f3bbf02abd"
    sha256               arm64_golden_gate: "bd4f57a06f6094f4da506bab687f6d4d18e82f39f26e8ba5838d78ccfcfd5ab9"
    sha256               arm64_tahoe:       "6cdfd6d27286504f5a6c431582ddc02aafda8b8994e739a3a205259cf9de912b"
    sha256               arm64_sequoia:     "5a40c91e5160bf222580a7d530ee246a1ef27783bcaa46696c8e390b5b882eaf"
    sha256 cellar: :any, arm64_linux:       "667391b42d4f9284f4054ae601f739c33bb4af9322b179557057498653ef792a"
    sha256 cellar: :any, x86_64_linux:      "5d8823608575c4c0407a8f68fa8af54828c7139b22d7be7c4147974cafceeb38"
  end

  depends_on "dotnet" # for dosai
  depends_on "node"
  depends_on "ruby"
  depends_on "sourcekitten"
  depends_on "trivy"

  resource "dosai" do
    url "https://github.com/owasp-dep-scan/dosai/archive/refs/tags/v5.1.0.tar.gz"
    sha256 "d698ad403ff0fff0efce36b2cf2599a28ac7ea9a818863ad1f57499e631b2ced"

    livecheck do
      url :url
    end
  end

  # For `npm` and `dotnet`
  allow_network_access! :build

  def dotnet = dep("dotnet").to_formula

  def install
    # https://github.com/cdxgen/cdxgen/blob/master/lib/managers/binary.js
    # https://github.com/AppThreat/atom/blob/main/wrapper/nodejs/rbastgen.js
    ruby_bin = dep("ruby").opt_bin
    cdxgen_env = {
      RUBY_CMD:         "${RUBY_CMD:-#{ruby_bin}/ruby}",
      SOURCEKITTEN_CMD: "${SOURCEKITTEN_CMD:-#{formula_opt_bin("sourcekitten")}/sourcekitten}",
      TRIVY_CMD:        "${TRIVY_CMD:-#{formula_opt_bin("trivy")}/trivy}",
    }

    system "npm", "install", *std_npm_args
    bin.install Dir[libexec/"bin/*"]
    bin.env_script_all_files libexec/"bin", cdxgen_env

    # Remove/replace pre-built binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "amd64" : Hardware::CPU.arch.to_s
    node_modules = libexec/"lib/node_modules/@cdxgen/cdxgen/node_modules"
    cdxgen_plugins = node_modules/"@cdxgen/cdxgen-plugins-bin-#{os}-#{arch}/plugins"
    paths_to_remove = %w[dosai trivy].map { |plugin| cdxgen_plugins/plugin }
    # Pre-built sourcekitten is only shipped for macOS
    paths_to_remove << (cdxgen_plugins/"sourcekitten") if OS.mac?
    # Remove pre-built osquery plugins for macOS arm builds
    paths_to_remove << (cdxgen_plugins/"osquery") if OS.mac? && Hardware::CPU.arm?

    rm_r(paths_to_remove)

    resource("dosai").stage do
      ENV["DOTNET_CLI_TELEMETRY_OPTOUT"] = "1"
      # .NET named mutexes need `XDG_RUNTIME_DIR` (or `USER`) on Linux, which build containers may lack
      ENV["XDG_RUNTIME_DIR"] = buildpath
      dosai_cmd = "dosai-#{os}-#{arch}"
      # .NET 11 SDK fails to bundle a single-file app with `AppHostRelativeDotNet`
      dotnet_path = dotnet.opt_libexec.relative_path_from(cdxgen_plugins/"dosai")
      args = %W[
        --configuration Release
        --framework net#{dotnet.version.major_minor}
        --no-self-contained
        --output #{cdxgen_plugins}/dosai
        --use-current-runtime
        -p:AppHostRelativeDotNet=#{dotnet_path}
        -p:AssemblyName=#{dosai_cmd}
        -p:DebugType=None
        -p:PublishSingleFile=false
      ]
      system "dotnet", "publish", "Dosai", *args
    end

    # Reinstall for native dependencies
    cd node_modules/"@appthreat/atom-parsetools/plugins/rubyastgen" do
      rm_r("bundle")
      system "./setup.sh"
    end

    generate_completions_from_executable(bin/"cdxgen", "completion", shell_parameter_format: :none,
                                                                     shells:                 [:bash, :zsh])
  end

  test do
    (testpath/"Gemfile.lock").write <<~LOCK
      GEM
        remote: https://rubygems.org/
        specs:
          hello (0.0.1)
      PLATFORMS
        arm64-darwin-22
      DEPENDENCIES
        hello
      BUNDLED WITH
        2.4.12
    LOCK

    assert_match "BOM includes 2 components and 2 dependencies", shell_output("#{bin}/cdxgen -p 2>&1")

    assert_match version.to_s, shell_output("#{bin}/cdxgen --version")
  end
end
