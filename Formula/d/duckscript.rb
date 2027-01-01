class Duckscript < Formula
  desc "Simple, extendable and embeddable scripting language"
  homepage "https://sagiegurari.github.io/duckscript"
  url "https://github.com/sagiegurari/duckscript/archive/refs/tags/0.14.0.tar.gz"
  sha256 "616f28ed7d608074e96940707249241677100b61c838cffb37636620184a6c96"
  license "Apache-2.0"
  head "https://github.com/sagiegurari/duckscript.git", branch: "master"

  bottle do
    manifest_sha256 "e167bcb8bb93173c23142b61773b3b244710dbb1c2904f34699704aaf7531b35"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "130999b91ecb19c9ab10ba9a1176d8a7ad424f3df25e3f1b7e06b86762535974"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eb7271b23e8a866f14d96f351f7c15a66def10a6d9e018fd8294ccf747735799"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c3d6cca3e5dee46944ee579d35fe169ffc4cb61266f0ed0317e6fb0b7c9b98d3"
    sha256 cellar: :any,                 arm64_linux:       "63a2c3cce7b9bc772667506590f8718aa3ff1b2f4aaaac5f2840ae9220d9368c"
    sha256 cellar: :any,                 x86_64_linux:      "cc46581685d7dd6dca4ceabd6defb6dff92cb97ff445dea386bd9dff323cbbea"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4" # Uses Secure Transport on macOS
  end

  conflicts_with "duck", because: "both install `duck` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Replace tls-rustls with tls-native
    features = "tls-native"
    system "cargo", "install", "--no-default-features", *std_cargo_args(path: "duckscript_cli", features:)
  end

  test do
    (testpath/"hello.ds").write <<~EOS
      out = set "Hello World"
      echo The out variable holds the value: ${out}
    EOS
    output = shell_output("#{bin}/duck hello.ds")
    assert_match "The out variable holds the value: Hello World", output
  end
end
