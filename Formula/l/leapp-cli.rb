class LeappCli < Formula
  desc "Cloud credentials manager cli"
  homepage "https://www.leapp.cloud/"
  url "https://registry.npmjs.org/@noovolari/leapp-cli/-/leapp-cli-0.1.66.tgz"
  sha256 "d472ce5c04e9362f306fe63bb651512bd080eac200ddb398931da9f01d9a3875"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "cbe5e0c1a73c52db611f1c2340240dd127d5e0ae4a20db75506ed6d822946cc9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b9827ae0aacea9b9c1887f9e4f438ebed83224eef381e81ef37f0f6ff7bb9d5d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7badcc1c6a06009609a64d82d0f2b7c290910b67b6df05b8bc91ef295bd55d33"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c6bcb715cb65364861deeb9aaa39f4d77339ee26cd4d250ee65c987e524fe492"
    sha256 cellar: :any,                 arm64_linux:       "9ae38f692c22e70127a0dfc3bd1e4faa65e8816b6f219d2ffc7d3111f6bdd3f5"
    sha256 cellar: :any,                 x86_64_linux:      "16b33d7958364da4f7b8507a1b67d46af06e043ab974ba802f19edd4bbd04fea"
  end

  depends_on "pkgconf" => :build
  depends_on "node"

  uses_from_macos "python" => :build

  on_linux do
    depends_on "python-setuptools" => :build
    depends_on "glib"
    depends_on "libsecret"
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Build keytar's native addon explicitly
    cd libexec/"lib/node_modules/@noovolari/leapp-cli/node_modules/keytar" do
      system "npm", "run", "build"
    end
  end

  def caveats
    on_macos do
      <<~EOS
        Only the `leap` CLI is installed. For Leapp.app:
          brew install --cask leapp
      EOS
    end
  end

  test do
    assert_match "Leapp app must be running to use this CLI",
      shell_output("#{bin}/leapp idp-url create --idpUrl https://example.com 2>&1", 2).strip
  end
end
