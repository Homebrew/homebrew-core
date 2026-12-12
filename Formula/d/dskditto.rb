class Dskditto < Formula
  desc "Ultra-fast duplicate file finder TUI/GUI"
  homepage "https://github.com/jdefrancesco/dskDitto"
  url "https://github.com/jdefrancesco/dskDitto/archive/refs/tags/v0.9.1.tar.gz"
  sha256 "f7fe86b18b007bcd2506d356664574635563c4db14b57980921bedf2856ab118"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "ecb6b1bba4d3fc01a6975c7bf6894a68380c77229d40547f1417ebd676d35378"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ba5266e5b8b561341ebc661b673197399545e477bd5b3b1ecdbae0ce81b928a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "36c67aa723eff16bb2957155a92db390ed8e7892ec981d2375c3d7a0ebc62c93"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c167eb086fc3883656a454449588686b3823d77adc5f32e0f9f6e7dde90cff1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "aa09ef9d287087bd3fb2c19938897aa9ceaa9afcda5950b64a91c3a7cb3368af"
    sha256 cellar: :any,                 x86_64_linux:      "27ced7ef41d1dbf9d3d5ab341b72fa1764f3cd37d0476cc62f831966afc54407"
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
