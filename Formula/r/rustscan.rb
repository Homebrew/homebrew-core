class Rustscan < Formula
  desc "Modern Day Portscanner"
  homepage "https://github.com/bee-san/RustScan"
  url "https://github.com/bee-san/RustScan/archive/refs/tags/3.0.0.tar.gz"
  sha256 "a1685b3fc524cbfea4bafdfd61e1f183a896b7c87d0343196c5ba8641581751f"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8f2f13305f4a24a85801330c19834558b9a27ec1e79c66e6a1306ca3124a89e7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a01dd1f1c82192c6b8b018384b7c533f574c8e6ba91ecf956bc1c7e8b167fefa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dbb98e126b5d3322273005eea13d8a50457c6fb0f3bf49427aa1743f1374c9dc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b5087fb2e13d530631cd6e91ee9a6274c029af80676dd522127c3c91e3cf2fd9"
    sha256 cellar: :any,                 arm64_linux:       "8a217d345d3f459dc9462daffdb3f44fc0e04949ce04588c3787ce7c73706d92"
    sha256 cellar: :any,                 x86_64_linux:      "a7d86fab77c572c1cd79d06ae16e0ac491abbc82fd025480b37a63f84cbeb87d"
  end

  depends_on "rust" => :build
  depends_on "nmap"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    refute_match("panic", shell_output("#{bin}/rustscan --greppable -a 127.0.0.1"))
    refute_match("panic", shell_output("#{bin}/rustscan --greppable -a 0.0.0.0"))
  end
end
