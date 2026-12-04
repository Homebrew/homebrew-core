class Zapp < Formula
  desc "Flash ZSA keyboards from your terminal"
  homepage "https://github.com/zsa/zapp"
  url "https://github.com/zsa/zapp/archive/refs/tags/v1.2.1.tar.gz"
  sha256 "11bff3b1c7bfabc87ae77a9115585ce71ccc3fe7cda540d0bfed1146c96567cc"
  license "MIT"
  head "https://github.com/zsa/zapp.git", branch: "main"

  bottle do
    manifest_sha256 "a5490861c05e28b108a2eea81b308f6341b0b1b88b6afa228d33851e295fe653"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cd9ca8a0a86df99b184401cd529175c15a8a53617453b4023a8977391f0f96c7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "51c26d90ae28f1ef0d79aced7f847d1f5a8de6d45a6f39a321ad559927345b74"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "73874052d0334a587e3eaa885c057952790b9bb30c93fe6831f69ee984b0134e"
    sha256 cellar: :any,                 arm64_linux:       "7df95873316ec569b628d385899c5f330f8b45c40fc7a377f25d7e84626dc188"
    sha256 cellar: :any,                 x86_64_linux:      "02f8fc1092f6ed0139e95763da472071a50d62848fb995624e3410ad12971f28"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "systemd" # for libudev
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "zapp")
    (lib/"udev/rules.d").install Dir["udev/*.rules"] if OS.linux?
  end

  test do
    firmware = testpath/"invalid.bin"
    firmware.write "not valid firmware"

    output = shell_output("#{bin}/zapp flash #{firmware} 2>&1", 1)
    assert_match "Error: Failed to load firmware", output

    assert_match version.to_s, shell_output("#{bin}/zapp --version")
  end
end
