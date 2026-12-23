class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.5.7.tar.gz"
  sha256 "35b22d1945e709cee278a09b7a009c0e129d47a555a6f87a6114b3f442d8f816"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e0bdb60872636040afec927534faa6724593dbe731849f87ac16fe6f6bfa77a7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "54c0a751347d88b721ba2a81a0288b7cd3a7a11e05be4c0c63477fdd6ff83187"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "06f924e9a393dc6785dc9abcec2acbf59a7524e3c59c1d0b3564919a73ff982a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0de62bd08251c2481f12ef530fc8641c28745f721188e35b3b9423b9ff4975c1"
    sha256 cellar: :any,                 arm64_linux:       "74e1b88e638b0fcb37128d8f57590641fb3e37bb7a4f110784d798b525231e0a"
    sha256 cellar: :any,                 x86_64_linux:      "6d6c767f6c066b463ca833bdde509bfa44c50ce11352053aa5f10964e57ffa2f"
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
