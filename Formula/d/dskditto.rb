class Dskditto < Formula
  desc "Ultra-fast duplicate file finder TUI/GUI"
  homepage "https://github.com/jdefrancesco/dskDitto"
  url "https://github.com/jdefrancesco/dskDitto/archive/refs/tags/v0.9.1.tar.gz"
  sha256 "f7fe86b18b007bcd2506d356664574635563c4db14b57980921bedf2856ab118"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "f91f6172cc0b86adff2da36fac104f3bab5c77f6d8c4fdb936a52cea681024fc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "98266d03e36b0beba5795107543e781e18ba828f4802e37f7ed43dd7a408ec5f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3f7b3f44d3375326f892e7e16433de53f4908dae1c2f0902714f24dd703311b5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8af61fd35093119f0885d90e9e5b37dcd98680f590d44128b0ecedb4217e5a78"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "778b63480d5f8265f9780fd0bc0e13cad6d83171ab2e0d22311e0b326c73dcd6"
    sha256 cellar: :any,                 x86_64_linux:      "489461e6671b96cdfac90206e1da62e92730aabd35c9ce9d66bfab30d6b1aa50"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/jdefrancesco/dskDitto/internal/buildinfo.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/dskDitto"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dskditto --version")
    assert_match "GUI support was not built", shell_output("#{bin}/dskditto --gui #{testpath} 2>&1", 1)

    (testpath/"a.txt").write "This is a test"
    (testpath/"b.txt").write "This is another test"
    cp testpath/"a.txt", testpath/"c.txt"
    output = shell_output("#{bin}/dskditto --remove 1 #{testpath} 2>&1")
    assert_match "Removed 1 duplicate", output
    assert_equal 1, [testpath/"a.txt", testpath/"c.txt"].count(&:exist?)
    assert_path_exists testpath/"b.txt"
  end
end
