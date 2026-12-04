class Promptfoo < Formula
  desc "Test your LLM app locally"
  homepage "https://promptfoo.dev/"
  url "https://registry.npmjs.org/promptfoo/-/promptfoo-0.127.0.tgz"
  sha256 "369d1f9d06583e2763c8df8604a78110b5699c6f569859a995129bebdb45f7d9"
  license "MIT"

  bottle do
    manifest_sha256 "913b04c2fe92aafe63b2079fa8a6f2b33aa58542e1a7159601747479464cd438"
    sha256 cellar: :any, arm64_golden_gate: "810f2d9c0f4f83d99070ea97ca36573cbddb85d27eef0ca231a86bae7c3e191f"
    sha256 cellar: :any, arm64_tahoe:       "def8e716b8407332e199927be4a6d044ac6ec0cac9e6a21eba17ca6213eb1790"
    sha256 cellar: :any, arm64_sequoia:     "8042e23f54f4992fc228b0cbf2d793014091ec5cdfb70cde06f8ecd633c63b12"
    sha256 cellar: :any, arm64_linux:       "70b6d0cde5b3a876ecbf061f8c15b137993836ceaabeccf8f3f79d2cfdf42274"
    sha256 cellar: :any, x86_64_linux:      "6fc093d6bdf98f9c2baca39ff69c1f681e94dff2afc6f5a90a88ef82c857dddb"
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

  def install
    # NOTE: We need to disable optional dependencies to avoid proprietary @anthropic-ai/claude-agent-sdk;
    # however, npm global install seems to ignore `--omit` flags. To work around this, we perform a local
    # install and then symlink it using `brew link`.
    (libexec/"promptfoo").install buildpath.children
    cd libexec/"promptfoo" do
      # openai 7.41+ declares a `google-auth-library <11` peer that conflicts with promptfoo's `^11`
      inreplace "package.json", '"openai": "^7.20.0"', '"openai": "7.40.0"'
      system "npm", "install", "--omit=dev", "--omit=optional", *std_npm_args(prefix: false)

      resource("libsql-js").stage do
        ENV.append_to_rustflags "--cfg tokio_unstable"
        system "cargo", "build", "--lib", "--release"

        arch = Hardware::CPU.arm? ? "arm64" : "x64"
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
