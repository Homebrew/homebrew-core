class SystemdLsp < Formula
  desc "Language server for systemd unit files"
  homepage "https://github.com/JFryy/systemd-lsp"
  url "https://github.com/JFryy/systemd-lsp/archive/refs/tags/v2026.12.03.tar.gz"
  sha256 "cc2177a721e1a08818ed4adb416c48b850ef0b3ad6c7f6ac2405013a9ece3803"
  license "MIT"

  bottle do
    manifest_sha256 "6987eda0785e3a3246be6b518ad40167338c62128b2a64821f6241109ddbe503"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "59544ed9c4a482432e43262c57bfb0b384802549d367e81f5983aed3252ed2a8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "91ef6fac793e3bd6de978c7f2deaf9331a3d47e9788e058b6cf09440db9e8280"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3380e2bffb21c13d9578a205952d65f25e7c232c5f0e5eca0ba5b1bb54855de7"
    sha256 cellar: :any,                 arm64_linux:       "a7885983bb60316d5030626caa784e601c3a89168dfe5e04015eaa2b74366332"
    sha256 cellar: :any,                 x86_64_linux:      "b74d4d72bce4ba29b72377629dc4f951a484f486f393f7ad7cc63c8416a64a26"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"test.service").write <<~EOS
      [Service]
      ExecTest=brew
    EOS
    assert_match "Unknown directive 'ExecTest' in [Service] section",
      shell_output("#{bin}/systemd-lsp test.service")
  end
end
