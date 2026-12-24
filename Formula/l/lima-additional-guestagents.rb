class LimaAdditionalGuestagents < Formula
  desc "Additional guest agents for Lima"
  homepage "https://lima-vm.io/"
  url "https://github.com/lima-vm/lima/archive/refs/tags/v2.3.2.tar.gz"
  sha256 "cf526bf8ae3d2afbbdbfe919ac60f0bdefff4b865de193ab2ccccb3a8be4ca14"
  license "Apache-2.0"
  head "https://github.com/lima-vm/lima.git", branch: "master"

  bottle do
    manifest_sha256 "54eda277c87d58e0e2b3e3fdbaa2307728bcda69106d63ddae927db200c904c6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a125df9b3f6fc7ca3d7e8d241024ff1e6641f49340299be2aced9899a09c59ce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9bd5c8891f2e325de57b8cb2c9758b5fe7a170ea80bd1ef962091f0bd8583248"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "90f43a6e5c46747fe859bbe13cb456ed29c1f00a3587106b6077b0d277c3b7c7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "57757dbf8148bfea6eafe4ac270e836f0178bdd0774d01f17459335b658e45c2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "18c34317afc4590483ceddd1e1314e0fbcdbd31349de22552dac4072fa5b8c79"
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
