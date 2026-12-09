class Sofka < Formula
  desc "Kubernetes TUI, reimagined in Rust"
  homepage "https://github.com/nklmilojevic/sofka"
  url "https://github.com/nklmilojevic/sofka/archive/refs/tags/v0.43.0.tar.gz"
  sha256 "c1cdffb4165f177953c52d7fc4174653fed775c098ed0f7d51a229c0a15a2852"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "41ec6f10cc24a71002760245ab614beb75cedf1e6c500d26d0cdd7d1fe31053d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3fc499fa9a3f5f57c70e76a2402fbfa3713e42356315d8641d6c56b781ab9d3e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5c097058d819a0cfcb41b4e08502ff31f16de76f65646cfa0c6ef71c2d3ec330"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0437f65925d8d94fc7465b0b6a84883ea2f1efbde0c33148c3a4787e3c517556"
    sha256 cellar: :any,                 arm64_linux:       "ab2c17b4d165ace819cb7a55662ea1818bfcae62e89b915058b3072685d1c590"
    sha256 cellar: :any,                 x86_64_linux:      "f498d25f92e20b5fbf7cfe41a213fb7ab478b7faa0a2d80a488ad0998fd21d00"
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
