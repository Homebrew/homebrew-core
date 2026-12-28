class Zeroclaw < Formula
  desc "Rust-first autonomous agent runtime"
  homepage "https://www.zeroclawlabs.ai/"
  url "https://github.com/zeroclaw-labs/zeroclaw/archive/refs/tags/v0.9.1.tar.gz"
  sha256 "7ad18f952ed474b90aa66484978da54676e95cfd39bc6fb79b758f63e4028bdf"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/zeroclaw-labs/zeroclaw.git", branch: "master"

  bottle do
    manifest_sha256 "e88d1f855373a713d09671a8547806c6106f424e441ca66ad91a28a0dfb95a37"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9d34008e37a926467c0326203d4d22887a3b1390e2f131b0e08dd16b8d841147"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1e8ec42c8cc74e3fbf18ba2708a8a041840edb2ab25ea1951a51032572a67b1a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fbd31e2e18a358da49cf7bf31721059eedfdd4640390b0393bf92fe2ae66f0d0"
    sha256 cellar: :any,                 arm64_linux:       "c1e0520feff9318c770e6453130dee363f5f3f969c38e1f930ba775f3f485bed"
    sha256 cellar: :any,                 x86_64_linux:      "9ee34432bf107aadccbff07237fabc0519a8a5cf1191eb58161a9bdd2bf0b2a1"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    system "cargo", "install", *std_cargo_args(path: "apps/zerocode")
  end

  service do
    run [opt_bin/"zeroclaw", "daemon"]
    keep_alive true
    working_dir var/"zeroclaw"
    environment_variables ZEROCLAW_WORKSPACE: var/"zeroclaw"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/zeroclaw --version")
    assert_match version.to_s, shell_output("#{bin}/zerocode --version")

    ENV["ZEROCLAW_WORKSPACE"] = testpath.to_s
    assert_match "ZeroClaw Status", shell_output("#{bin}/zeroclaw status")
    assert_path_exists testpath/"config.toml"
  end
end
