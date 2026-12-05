class Sofka < Formula
  desc "Kubernetes TUI, reimagined in Rust"
  homepage "https://github.com/nklmilojevic/sofka"
  url "https://github.com/nklmilojevic/sofka/archive/refs/tags/v0.42.1.tar.gz"
  sha256 "73bd48ed314d14b9ecc7663b3c68fb7628a21999cf1da2b5a1b06534adfa6307"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "4e70120de42d139bd667cb7a3512a32bfd9c2367f46ed57fb325529e42d9fd03"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2ee8c9d0d8f3e95c49ef35acd3fbdf657224709e222889932500186002f74301"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0347e903cc0915d6c6938150c5d57eb276389e9a8d2c586295351f7c4fe6c1ea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f71415cc1cc1895371beb338de635ece6b99c9f41a849040d877c82489ae49f6"
    sha256 cellar: :any,                 arm64_linux:       "3909044639ebadd79eaa642e4ecf66b52f83559435b98293f59ccc257b4ef1cc"
    sha256 cellar: :any,                 x86_64_linux:      "329054ae223b838a2a3eef838dceddf488dbdd7d9376cd27db0106a872c7bc34"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"sofka", "completion")
  end

  test do
    assert_equal "sofka #{version}\n", shell_output("#{bin}/sofka --version")
    assert_match "failed to read kubeconfig", shell_output("#{bin}/sofka --check 2>&1", 1)
  end
end
