class Prog8 < Formula
  desc "Compiled programming language targeting the 8-bit 6502 CPU family"
  homepage "https://prog8.readthedocs.io"
  url "https://github.com/irmen/prog8/archive/refs/tags/v14.0.tar.gz"
  sha256 "f8e6b387d72c129cb4ba851cca82bd2798826853f017a1b8723378aab2b7b30d"
  license "GPL-3.0-only"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4eae9b30a5b68262db46a428d5098e3d2ad3bc5a0967791611ae244a2a5a0fa6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "378fef63a3b4ff7046e1db0752c8084479594751e73ed5efe23f07bbebcc9c17"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0de0f624eb3eb55556f69e4ebadedfab290b079851a44360ec611d71cdebf036"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e05649f8ad07e93ff4123e51b79ccba105b3e3056ef5852a3ac4242c7b6d634f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d38670894bf265060dc104191e7444ca70fb432b1ad3d211a683ac5cec6c47ad"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "33ba979f7a19196974c21eef6dae2ff6ff1a8dbf12bfb7f35910bee4a5257114"
  end

  depends_on "gradle" => :build
  depends_on "kotlin" => :build

  depends_on "openjdk"
  depends_on "tass64"

  allow_network_access! :build

  def install
    system "gradle", "installDist"

    libexec.install Dir["compiler/build/install/prog8c/*"]
    (bin/"prog8c").write_env_script libexec/"bin/prog8c", JAVA_HOME: formula_opt_prefix("openjdk")
    rm_r(libexec/"bin/prog8c.bat")

    pkgshare.install "examples"
  end

  test do
    system bin/"prog8c", "-target", "c64", "#{pkgshare}/examples/primes.p8"
    assert_match "; 6502 assembly code for 'primes'", (testpath/"primes.asm").readlines.first
  end
end
