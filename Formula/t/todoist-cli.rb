class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-7.9.2.tgz"
  sha256 "12ad619f034b0344ec76571c359208971d960145721e7d3e291d7f7763a7f5c2"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "9a5ba8307122dbcebd166d1080a9afd7a120d6b66972147bc56c7a0b40bc0f8b"
    sha256 cellar: :any,                 arm64_golden_gate: "a8b3fb112d32c9b7790121348d7a4539e25345d90981c650c0f771ba760fb061"
    sha256 cellar: :any,                 arm64_tahoe:       "ec3749e63ccb1141bbec3da6c1c7d1c9635a59c7d4d345696aa2c0f46aa3e32f"
    sha256 cellar: :any,                 arm64_sequoia:     "fb1704da81dcf64af216eb8f3813433b37ecc82e95bfe18d62053b8247176448"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1241f4cd296fbc4ab74a4f9402a972bb5d3cea2d16aea9ae3066493b67878390"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4182c2a72130f91f539e04cbfb93a7b3300250aa8d12ace7ed4a39badb913010"
  end

  depends_on "rust" => :build
  depends_on "node"

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "dbus"
  end

  resource "app-path" do
    on_macos do
      url "https://github.com/sindresorhus/app-path/archive/refs/tags/v4.0.0.tar.gz"
      sha256 "55e8955d8a7748796c753d85056169338abc7b6fc4416fd5aaf89671770efcb2"

      livecheck do
        url "https://raw.githubusercontent.com/todoist/todoist-cli/v#{LATEST_VERSION}/package-lock.json"
        regex(/^v?(\d+(?:\.\d+)+)$/i)
        strategy :json do |json, regex|
          json.dig("packages", "node_modules/app-path", "version")&.[](regex, 1)
        end
      end
    end
  end

  resource "keyring" do
    url "https://github.com/Brooooooklyn/keyring-node/archive/refs/tags/v2.1.2.tar.gz"
    sha256 "b461a450df324a73219c6352186b95e4501b3f9099b876b023c9cdcf1d8cbf9d"

    livecheck do
      url "https://raw.githubusercontent.com/todoist/todoist-cli/v#{LATEST_VERSION}/package-lock.json"
      regex(/^v?(\d+(?:\.\d+)+)$/i)
      strategy :json do |json, regex|
        json.dig("packages", "node_modules/@napi-rs/keyring", "version")&.[](regex, 1)
      end
    end
  end

  resource "npm-lock" do
    url "https://raw.githubusercontent.com/todoist/todoist-cli/v6.1.0/package-lock.json"
    sha256 "f22cda84b50434fc2ab4161b025b95f8d2e386a47604c35ee42313ea005c9736"

    livecheck do
      formula :parent
    end
  end

  deny_network_access!

  def fetch
    buildpath.install resource("npm-lock")
    # npm can keep optional peers of development dependencies with --omit=dev.
    system formula_opt_libexec("node")/"bin/npm", "pkg", "delete", "devDependencies"
    system "npm", "ci", "--omit=dev", "--no-audit", *std_npm_args(prefix: false)

    resource("keyring").stage buildpath/"keyring"
    cd "keyring" do
      if OS.linux?
        # Use Homebrew's D-Bus and prune the unused crates from the lockfile.
        inreplace "Cargo.toml", ', "vendored"', ""
        system "cargo", "update", "--workspace"
      end
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    node_modules = buildpath/"node_modules"
    rm_r node_modules.glob("@napi-rs/keyring-*")
    arch = Hardware::CPU.arm? ? "arm64" : "x64"
    keyring_target = OS.mac? ? "darwin-#{arch}" : "linux-#{arch}-gnu"

    cd "keyring" do
      system "cargo", "build", "--lib", "--release", "--locked", "--offline"
      cp "target/release/#{shared_library("libnapi_keyring")}",
         node_modules/"@napi-rs/keyring/keyring.#{keyring_target}.node"
    end

    app_path = node_modules/"app-path/main"
    if OS.mac?
      resource("app-path").stage do
        system ENV.cc, "main.m", "-fmodules", "-framework", "AppKit", "-o", app_path
      end
    else
      rm app_path
    end

    libexec.install "CHANGELOG.md", "dist", "node_modules", "package.json", "scripts"
    chmod 0755, libexec/"dist/index.js"
    bin.install_symlink libexec/"dist/index.js" => "td"
  end

  def caveats
    <<~EOS
      Looking for the third-party Go CLI previously published under this
      name (by sachaos)? It has been renamed. Install it with:
        brew install todoist-cli-go
    EOS
  end

  test do
    assert_match "#{version} (", shell_output("#{bin}/td changelog --count 1")
    system "node", "-e", "require(process.argv[1])", libexec/"node_modules/@napi-rs/keyring"
  end
end
