class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.91.2.tar.gz"
  sha256 "b0d17fc043dbd1b8d2f3b970fce37f1c389e374f0f7110cd0de94d0bdb21244f"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "97e68f88f05ad4d11031fb62eb919e9b8a78d993e51cb34dca6593a9c95feb7e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "754261927211e9c9de7ea3436bd4a02e4c2cedd4f6b6197ca10435fb485e667f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d21a7320aed5c0f5235297128a82801320c428ce4e548e718301d8a4a893f9b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ba92d814b1f66d4cf4c9df7bf8e3165cb379980aa2ae1c7ec5dd011bc32b845e"
    sha256 cellar: :any,                 arm64_linux:       "4a55dd9f12161b6468050cbf07278b500c2e640582df1d0408994004742982ad"
    sha256 cellar: :any,                 x86_64_linux:      "3540fc608cb4d3e86274d990b5a112910d2fa6938a27c3adb726b00c12e7879a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"railway", "completion")
  end

  test do
    output = shell_output("#{bin}/railway init 2>&1", 1).chomp
    assert_match "Unauthorized. Please login with `railway login`", output

    assert_equal "railway #{version}", shell_output("#{bin}/railway --version").strip
  end
end
