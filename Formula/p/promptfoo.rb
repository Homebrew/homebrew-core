class Promptfoo < Formula
  desc "Test your LLM app locally"
  homepage "https://promptfoo.dev/"
  url "https://registry.npmjs.org/promptfoo/-/promptfoo-0.128.0.tgz"
  sha256 "ea000ccdb429a93f0b8c38ab261c04534ce31a3c8870fa2aa4a89c69936498c4"
  license "MIT"

  bottle do
    manifest_sha256 "4e386962ac3998f0cb29cbda0a1af51f5791b77f11b7c09275ce6cd5396d304f"
    sha256 cellar: :any, arm64_golden_gate: "db7e8a6a5ab283d6f5466834cef87f38169725ec56642e6ca3a8ae8daf732a15"
    sha256 cellar: :any, arm64_tahoe:       "9d34f84b04a65b4546715d4ef8df56354ed6fc1b483bb4c6e3fabc252547a9a9"
    sha256 cellar: :any, arm64_sequoia:     "e291ea58923e7d12d0dcb12d0710884f9e0afd34a8a77da7d6cf9a0fc59d3070"
    sha256 cellar: :any, arm64_linux:       "191e44e4cf1c51a56916a77fb7c17d7c86c57e8de9aacd0bc912902b2cb02819"
    sha256 cellar: :any, x86_64_linux:      "3db94039bcbc583db43ec907fbfc7c922ae47983ab2d791ccf9b740394c5a3c2"
  end

  depends_on "cmake" => :build # for `libsql-js` > `libsql-ffi`
  depends_on "rust" => :build # for `libsql-js`
  depends_on "node"

  resource "libsql-js" do
    url "https://github.com/tursodatabase/libsql-js/archive/refs/tags/v0.5.29.tar.gz"
    sha256 "e7ccf7f0ade06158bac3f5fffe69d9707741940678aadec75319713e21b57c21"

    livecheck do
      url :url
      regex(/^v?(\d+(:?\.\d+)+)$/i)
    end
  end

  deny_network_access!

  def fetch
    resource("libsql-js").stage do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
    # NOTE: We need to disable optional dependencies to avoid proprietary @anthropic-ai/claude-agent-sdk;
    # however, npm global install seems to ignore `--omit` flags. To work around this, we perform a local
    # install and then symlink it using `brew link`.
    system "npm", "install", "--omit=dev", "--omit=optional", *std_npm_args(prefix: false)
  end

  def install
    (libexec/"promptfoo").install(buildpath.children - [Pathname(Dir.home)])
    cd libexec/"promptfoo" do
      resource("libsql-js").stage do
        ENV.append_to_rustflags "--cfg tokio_unstable"
        system "cargo", "build", "--lib", "--release"

        arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
        libsql_target = OS.mac? ? "darwin-#{arch}" : "linux-#{arch}-gnu"
        binding_dir = libexec/"promptfoo/node_modules/@libsql/#{libsql_target}"

        binding_dir.install "target/release/#{shared_library("liblibsql_js")}" => "index.node"
      end

      with_env(npm_config_prefix: libexec) do
        system "npm", "link"
      end
    end

    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    ENV["PROMPTFOO_DISABLE_TELEMETRY"] = "1"

    system bin/"promptfoo", "init", "--no-interactive"
    assert_path_exists testpath/"promptfooconfig.yaml"
    assert_match 'description: "My eval"', (testpath/"promptfooconfig.yaml").read

    assert_match version.to_s, shell_output("#{bin}/promptfoo --version")
  end
end
