class Betterleaks < Formula
  desc "Secrets scanner built for configurability and speed"
  homepage "https://betterleaks.com"
  url "https://github.com/betterleaks/betterleaks/archive/refs/tags/v2.0.3.tar.gz"
  sha256 "ed864ac46d9a660fdc2e5d1c71887aff337cf69fce283bd60ad8321ce46963e5"
  license "MIT"
  head "https://github.com/betterleaks/betterleaks.git", branch: "main"

  bottle do
    manifest_sha256 "f5ce12749acdd9546384160d80db9bf85f8eaec20dd44b376353eb3648727d29"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f956f7fd1744200d05b29fbce86d41ba9fc99f85d64ac6f712ea1add08724695"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f956f7fd1744200d05b29fbce86d41ba9fc99f85d64ac6f712ea1add08724695"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f956f7fd1744200d05b29fbce86d41ba9fc99f85d64ac6f712ea1add08724695"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0b87c0b506cfb7b399e27630d9703d04a9016f2ffd64e9d0ad51b516919a14b8"
    sha256 cellar: :any,                 x86_64_linux:      "b4271449399971f4f11d8a84858f7aeaff0d278a16ccab7ea0bca2045adf4f79"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/betterleaks/betterleaks/v2/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/betterleaks --version")

    (testpath/"betterleaks.toml").write <<~TOML
      title = "test-config"

      [[rules]]
      id = "custom-secret"
      regex = '''SECRET_[A-Z0-9]{8}'''
    TOML

    (testpath/"secrets.txt").write "prefix SECRET_ABC12345 suffix"

    report = testpath/"report.json"
    output = shell_output(
      "#{bin}/betterleaks fs --silent --log-level error " \
      "--config #{testpath}/betterleaks.toml " \
      "--output #{report} #{testpath}/secrets.txt 2>&1",
      1,
    )
    assert_empty output

    findings = JSON.parse(report.read)["findings"]
    assert_equal 1, findings.length
    assert_equal "custom-secret", findings.first["rule_id"]
  end
end
