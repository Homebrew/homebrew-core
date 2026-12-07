class Triangle < Formula
  desc "Convert images to computer generated art using Delaunay triangulation"
  homepage "https://github.com/esimov/triangle"
  url "https://github.com/esimov/triangle/archive/refs/tags/v2.0.1.tar.gz"
  sha256 "b06e908410d6ca05150bf1790ffa636c52549c64f6854f6b4163c16a9c020da9"
  license "MIT"

  bottle do
    manifest_sha256 "044287b4f27e7538f54c2e324e496dfbf043fe2ab6ffab7f96983b0d211a7d62"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d60a84050b8823501036d9a839e6d18e4fcd7cda684325c0104483c91a0472bf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d60a84050b8823501036d9a839e6d18e4fcd7cda684325c0104483c91a0472bf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d60a84050b8823501036d9a839e6d18e4fcd7cda684325c0104483c91a0472bf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2ee376a179b39c00855cf5028030c58e148a7748528106e19a5bcd0ad17386e1"
    sha256 cellar: :any,                 x86_64_linux:      "8f21200dea29dc3378292eb395f166cf79a3c1693188b85297fd8da646df6ac3"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    system "go", "build", "-mod=vendor", *std_go_args, "./cmd/triangle"
  end

  test do
    system bin/"triangle", "-in", test_fixtures("test.png"), "-out", "out.png"
    assert_path_exists testpath/"out.png"
  end
end
