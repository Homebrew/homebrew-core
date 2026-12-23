class Mp4v2 < Formula
  desc "Read, create, and modify MP4 files"
  homepage "https://mp4v2.org"
  url "https://github.com/enzo1982/mp4v2/releases/download/v2.1.4/mp4v2-2.1.4.tar.bz2"
  sha256 "f4c74e7f3118122e989c6b1f2f34811f6bec86a578a6471428a78b2fb40ed877"
  license "MPL-1.1"

  bottle do
    manifest_sha256 "65c6f635491b9dcd2630fafa0ee6ad43d554c59a4cf745b8ed4f6bd93ac85a45"
    sha256 cellar: :any, arm64_golden_gate: "88ef8987a75b0522751d099371eaf5a45b95d556683d2be811a1a7e4224fbd9b"
    sha256 cellar: :any, arm64_tahoe:       "8809937d61b407f20873c85060d513bc8bb0bff0e66ce87f88f1d0c3a12c4f46"
    sha256 cellar: :any, arm64_sequoia:     "4b0ba6328f482feef0c9b4390bbc6163c42530028e7c8dee7dc23ccfdd55e060"
    sha256 cellar: :any, arm64_linux:       "3dcb091933bcc57a6e3ea2195b1f0a693861300895ca8638b9a97b6df4b853a7"
    sha256 cellar: :any, x86_64_linux:      "1f15fcabea659be91b4511f76d6a01b591bdcebfcf7d0955a313c2e07971c3f3"
  end

  depends_on "pkgconf" => :build

  conflicts_with "bento4", because: "both install `mp4extract` and `mp4info` binaries"

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    system "make"
    system "make", "install"
    system "make", "install-man"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mp4art --version")
  end
end
