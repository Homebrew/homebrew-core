class Hl < Formula
  desc "Fast and powerful log viewer and processor"
  homepage "https://github.com/pamburus/hl"
  url "https://github.com/pamburus/hl/archive/refs/tags/v0.36.8.tar.gz"
  sha256 "059cb6493c6542772e027182325e8f4c3e52af2d0d8dc50f5c91f1c217c28f3d"
  license "MIT"
  head "https://github.com/pamburus/hl.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b4c9ee110873eede71ded97646d28687a646f2565158bc374c888fb376460d9f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "18dba7a54a40c62ad40dfaf497d4fe30d6cbcb84170d805867c09eedead54cd4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "521deeff2f87e08b16f3481dde06ae6fee78ff2f4047afe2d05e21e351c59294"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7d0da6267a24654b35d4d3f60155a064ddbccc65531a12190295ec857db840a1"
    sha256 cellar: :any,                 arm64_linux:       "5bcf6c43e96d7eb1afb02f352a62b37ed34133770b6daec869ed284067812f5c"
    sha256 cellar: :any,                 x86_64_linux:      "0ce0dca7f94c21913b8336dc131f7d3113bbc1496a8ad1cbb99a61eb07183f8d"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"hl", "--shell-completions")
    (man1/"hl.1").write Utils.safe_popen_read(bin/"hl", "--man-page")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hl --version")

    (testpath/"sample.log").write <<~EOS
      time="2026-02-28 12:00:00" level=INFO msg="Starting process"
      time="2026-02-28 12:01:00" level=ERROR msg="An error occurred"
      time="2026-02-28 12:02:00" level=INFO msg="Process completed"
    EOS

    output = shell_output("#{bin}/hl --level ERROR sample.log")
    assert_equal "2026-02-28 12:01:00.000 [ERR] An error occurred", output.chomp
  end
end
