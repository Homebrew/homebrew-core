class Hl < Formula
  desc "Fast and powerful log viewer and processor"
  homepage "https://github.com/pamburus/hl"
  url "https://github.com/pamburus/hl/archive/refs/tags/v0.36.7.tar.gz"
  sha256 "5c31470cfcb8975223c9d406b2dcce36105414a6eb563686f84fe99141305e1a"
  license "MIT"
  head "https://github.com/pamburus/hl.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d4c4c02cb5b759a86c9309f0898295683de875d939f028983bf3f42a120aebaf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c41ac52dc53a7c71ebac2ae49dd667d08bf0775bb4310c4e27c3d8b7df3058b1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "73f6ad712f5c5ed21de253da847f95e20164ced03ed06880c01ca5d473049e00"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a3b0b42765e3e2a0a96dad5cb61f676be61f3c66b1e31016ddc977b581b5d9f7"
    sha256 cellar: :any,                 arm64_linux:       "c00c9ea0a15caa2878119a42da089e93c658aec401914d2e743bb55460982a94"
    sha256 cellar: :any,                 x86_64_linux:      "989cfae5122a351f856ad5a3f14cffcdea65d2edea781a010f759ee7a84a7c65"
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
