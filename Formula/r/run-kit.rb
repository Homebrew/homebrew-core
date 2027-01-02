class RunKit < Formula
  desc "Universal multi-language runner and smart REPL"
  homepage "https://github.com/Esubaalew/run"
  url "https://github.com/Esubaalew/run/archive/refs/tags/v0.10.1.tar.gz"
  sha256 "cc53776d57e2c479d565e5f7d2a580df4c914aac31575e926500d0f8dfc2a651"
  license "Apache-2.0"
  head "https://github.com/Esubaalew/run.git", branch: "master"

  bottle do
    manifest_sha256 "4e93bab4dd19a58541cb975c4d614164c9b9870b71cc78c62a3421cb607c4a1a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2e669a093a6273db6baa2cb0ce232eb38198cbba1ca23661e2a2f614bb384d62"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "806945d13a0f1970e50cb3f43683981fa12ed6a307f961aba6e9bc46509eb0f5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d97c0dace830f5f8cb8734fa5087dae0f7c14d97075668cac82436d2c76eb2a1"
    sha256 cellar: :any,                 arm64_linux:       "e10071d2b10d1e78777d86e3d4c767e91726106a163ddcab0c5a2073b0e85434"
    sha256 cellar: :any,                 x86_64_linux:      "8bc06b58c35f80f729795f85679ea93cb029ac952a2931728ae23e9e98d79d55"
  end

  depends_on "rust" => :build

  conflicts_with "run", because: "both install a `run` binary"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "brew", shell_output("#{bin}/run bash \"echo brew\"")
  end
end
