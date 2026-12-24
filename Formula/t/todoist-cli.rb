class TodoistCli < Formula
  desc "Official command-line interface for Todoist"
  homepage "https://github.com/todoist/todoist-cli"
  url "https://registry.npmjs.org/@todoist/cli/-/cli-8.1.0.tgz"
  sha256 "d8252c54db7b3d25a8401992a8c3de354628da8cec93ffe644974086138254cf"
  license "MIT"

  bottle do
    manifest_sha256 "0d04dc577fbecb42beb4e02d2a2808889132c49e20640976c62d86d5311ca656"
    sha256 cellar: :any,                 arm64_golden_gate: "5b677d9a48b262ca1e5534f77ec9d544a663bea449f0eb9c2c66f3af19e6701a"
    sha256 cellar: :any,                 arm64_tahoe:       "7c2ff06d980fc03f4b10571667564222b2ba668199c09131519edcaea1083494"
    sha256 cellar: :any,                 arm64_sequoia:     "ae5067c845698879e70f50c274971f0661f6af2ecd29efcc1ddb5f638b043e30"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a2f96a9a85b6bd8e921551770b0a1ef766e1083d734458bce11522acff71dddc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2adabc93220e90f8e3b9c651d637331d43f1e0791b356d77fa61c96cc781d540"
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
