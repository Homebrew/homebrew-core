class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.5.10.tar.gz"
  sha256 "03fdc82cbea71553c596a8a2d3b22ffe0252f7f7c2dd2348ed80823143fa7550"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7017092eaf20e66589014e64a2a5ac0a49f1cedc862c8d2d6c2d55deafd6d3f7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "351f4125e21207d53c9df9161bd6debf8fb7f7eccdff12284150a567c46b1b18"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aad307cd66e1f18c433a1fcafdd367f0ec4d450e53039f8ef40d4b08dad261df"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "895deb3c9a2f58000471afaf755c612c9c436925d71923b47e957df1a2e57dc1"
    sha256 cellar: :any,                 arm64_linux:       "22d80038713833411ded931dd338b0bc3cf3e7a9d6f1eabc9ae08cacbdc038c7"
    sha256 cellar: :any,                 x86_64_linux:      "d5297a8b19156675f6186129aea164dce8e111cd99f021493f90f723b36d1397"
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
