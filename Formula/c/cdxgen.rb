class Cdxgen < Formula
  desc "Creates CycloneDX Software Bill-of-Materials (SBOM) for projects"
  homepage "https://github.com/cdxgen/cdxgen"
  url "https://registry.npmjs.org/@cdxgen/cdxgen/-/cdxgen-13.12.1.tgz"
  sha256 "1f274e913349669393186dff0b71b36564110af202ed0149f8e7d3131d490643"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "7b6d601bea3ed43b7fb25fa5b5e6377bcc5ef92827dbf06604ab2e95bf95fa41"
    sha256               arm64_golden_gate: "c46e3a7f115bd9d0c84dfb17062ae4ccd1fd7045cd0aedbaac7075a61848b905"
    sha256               arm64_tahoe:       "234d72552b0b860c4b1217b5dac9674a566861110e809b21ec4913f9e85651de"
    sha256               arm64_sequoia:     "a7728520e785cb3e8697a11386d0f5072ab563f703967c22f1d900b07ea544e1"
    sha256 cellar: :any, arm64_linux:       "1fe977c342d2361c9ef6af3973d6a573d96f01901e2f892bdd8a9267643435d8"
    sha256 cellar: :any, x86_64_linux:      "f5886721b7623e56d6be3037a1b747044c61b0ede15ee1d3f0e661bb7f585611"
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
