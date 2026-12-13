class Dskditto < Formula
  desc "Ultra-fast duplicate file finder TUI/GUI"
  homepage "https://github.com/jdefrancesco/dskDitto"
  url "https://github.com/jdefrancesco/dskDitto/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "18d924e0344af717590d04f94c5684bcd2da1b22e14ead159c31827ce7517d70"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "29f684bbbe9b4350f1b05e258a870238197436209bdcaff8284b2d17ab8479f4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e97fa584bf9fadfb00bb0dfde89635437308331dbeaa8f8b588809227d488fac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b41ea6eb83a775f0d68e961fe4885ed5a004731e24b4d304a1c3c875030e754d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8b277e36291fd13fa74672b6ac61e8b034f53facfb4a069b4b98c40b961b154c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3f26e271fff6d80424a532d033bf7f27d81cd8ec92cd0e659384ef539c54da53"
    sha256 cellar: :any,                 x86_64_linux:      "fbaf3fcd027e312aa338d82330b244140db8b93ae1981ebdb1599a34f0987072"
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
