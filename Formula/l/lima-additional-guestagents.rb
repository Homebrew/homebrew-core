class LimaAdditionalGuestagents < Formula
  desc "Additional guest agents for Lima"
  homepage "https://lima-vm.io/"
  url "https://github.com/lima-vm/lima/archive/refs/tags/v2.3.1.tar.gz"
  sha256 "5749c82356f6e6daedd1490b56ec74351df724789ba81c80eaee5b2e0e96bb99"
  license "Apache-2.0"
  head "https://github.com/lima-vm/lima.git", branch: "master"

  bottle do
    manifest_sha256 "94ac8da779ebb2020ca2bff107b203f420ca102f2a3c497547bd8c32d534ceb4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1eaceca5dd8ce10b5771182c8cda53d137d07ee0a3f8808fec94e9759bf50522"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "815f4be19a9d36a0db84971500cd5d99556a0c1f128be9a9d0c895f1cb47b704"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "30df8592c802c09f6d6ea4830af1a52573df3be069f9c4c4c60eb13c8aaea0c1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8a97f535ab78f2028ba19255b9077374bcf1c495d8244aef3f511fae5a4dab5f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2118646dee16ee584ff5ef66ae159d9ddc23132427ce4edef6da90ff6dcc755a"
  end

  depends_on "go" => :build
  depends_on "lima"
  depends_on "qemu"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    if build.head?
      system "make", "additional-guestagents"
    else
      # VERSION has to be explicitly specified when building from tar.gz, as it does not contain git tags
      system "make", "additional-guestagents", "VERSION=#{version}"
    end

    bin.install Dir["_output/bin/*"]
    share.install Dir["_output/share/*"]
  end

  test do
    info = JSON.parse shell_output("limactl info")
    assert_includes info["guestAgents"], "riscv64"
  end
end
