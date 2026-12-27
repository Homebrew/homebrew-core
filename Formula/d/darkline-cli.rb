class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.7.5.tar.gz"
  sha256 "dc43c1e9255789277b9150926deeebc6446ab35573d56b8446eb5288e2550d5d"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1d60415da8608f6dc775640a3afae6ff648fee60ad7fd5558732d291f99781ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "84838a1fc6bdbd10e149c0cabad6a046cacc777679e0619cd13b0ecde40b839f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bca9ddff4d89cb4ea091cc341f1bb59fb0b6ab18315151850be7f986de129453"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ea6d66c746818354bdc35fb61f88f36ae41b1e6835892736e1b66859492e060d"
    sha256 cellar: :any,                 arm64_linux:       "911e7db30a76244bad0d2a57833f3bb06227fa5531c695f19a25f1d1e47e5d4e"
    sha256 cellar: :any,                 x86_64_linux:      "2f0e19baab837b0fbf772bd0ee427cbe1d74041a5ede3e5ffab735c8dcfec3e3"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "apps/cli/Cargo.toml"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/cli")
  end

  def caveats
    on_macos do
      <<~EOS
        Only the `darkline` CLI is installed. For Darkline.app:
          brew install --cask darkline
      EOS
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/darkline --version")

    system bin/"darkline", "create", "-o", testpath/"sample.pdf"
    assert_path_exists testpath/"sample.pdf"
    info = JSON.parse(shell_output("#{bin}/darkline info --json #{testpath}/sample.pdf"))
    assert_equal 1, info["page_count"]
  end
end
