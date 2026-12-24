class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-8.0.4.tgz"
  sha256 "35d8b4c4377c1589aed9d3844be3971d31d4ddc35550602e70460925540220fd"
  license "MIT"

  bottle do
    manifest_sha256 "6158a1a982e78b8cef0ab2b3c8b43e0f82d9848ffc767db7b3cdc3d92670b514"
    sha256 cellar: :any,                 arm64_golden_gate: "f6e822a103b4069a770164f2ed5ab952de6310c054e91c6a2629139188832df5"
    sha256 cellar: :any,                 arm64_tahoe:       "21b65c7e76c123995037fb90922fe28c25f2bc8911abdef2efdc1eca6f1fef87"
    sha256 cellar: :any,                 arm64_sequoia:     "31fedb8c937853fb90576162f6607dcaec677f16f3f21649be77ae3606c1324c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2aaedb576448c0d7c7a4ddfd1cb045532b7fa0bf7f1e6e80e6359d141315022b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "15ad65c0fc5ea958d72979cb59448caf95bdaf9e7e1c8c4a60c24df9b788fee2"
  end

  depends_on "rust" => :build
  depends_on "node"

  resource "keyring" do
    url "https://github.com/Brooooooklyn/keyring-node/archive/refs/tags/v2.1.3.tar.gz"
    sha256 "e5e626dacf2a3d5474258e12a90d642631b8aa768c691def81384efd3293aca8"

    livecheck do
      url "https://raw.githubusercontent.com/todoist/todoist-cli/v#{LATEST_VERSION}/package-lock.json"
      regex(/^v?(\d+(?:\.\d+)+)$/i)
      strategy :json do |json, regex|
        json.dig("packages", "node_modules/@napi-rs/keyring", "version")&.[](regex, 1)
      end
    end
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    return unless OS.mac?

    node_modules = libexec/"lib/node_modules/@todoist/cli/node_modules"

    resource("keyring").stage do
      system "cargo", "build", "--lib", "--release"
      dylib = Pathname.pwd/"target/release/libnapi_keyring.dylib"
      node_modules.glob("@napi-rs/keyring-darwin-*/*.node").each do |prebuilt|
        cp dylib, prebuilt
      end
    end

    deuniversalize_machos node_modules/"app-path/main"
  end

  def caveats
    <<~EOS
      Looking for the third-party Go CLI previously published under this
      name (by sachaos)? It has been renamed. Install it with:
        brew install todoist-cli-go
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/td --version")
  end
end
