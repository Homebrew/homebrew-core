class Rmpc < Formula
  desc "Terminal based Media Player Client with album art support"
  homepage "https://mierak.github.io/rmpc/"
  url "https://github.com/mierak/rmpc/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "6e77b98b3e0f95b88d4eb51b3e952cd5f4497bf2dbdd4ea4c615aca7d3fc969c"
  license "BSD-3-Clause"
  head "https://github.com/mierak/rmpc.git", branch: "master"

  bottle do
    manifest_sha256 "0836d5c463bbe67a5b63276f49658fb148142a1e32f8f250d323f2c506283d00"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8f46c31a45550b94057d0f554b33c643e060ed7a3fecc8047c26e97313621a1c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eae3f3a66d109441455c7d5a9ba1715b9acc66e3f9895a5cf78a68a723ff46eb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "68c43267335e51ed5661c97ac724fe0e596d4fa9b0b78eca3f9545e2dbd658b5"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "3416e2dc5f8227d8cd758c78b92d7c6eb24e4a9e0f3cff2de1375912447f1f88"
    sha256 cellar: :any_skip_relocation, sonoma:            "3eb5dc539954b54a5893ef01575b147e9b6a214dd94930d96a83b2c92b834996"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2246972890356c390f9c500cbb6686528a8072bbb84a2b3a3ae242e7f8cbe269"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "cfb467d5b4fd4950b62fc7023e5e4d852755325e6d9d79c6fabedc171e0f4030"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "rmpc")
  end

  test do
    assert_match(/#!\[enable/, shell_output("#{bin}/rmpc config"))
  end
end
