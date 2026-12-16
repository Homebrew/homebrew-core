class Betterleaks < Formula
  desc "Secrets scanner built for configurability and speed"
  homepage "https://betterleaks.com"
  url "https://github.com/betterleaks/betterleaks/archive/refs/tags/v2.0.3.tar.gz"
  sha256 "ed864ac46d9a660fdc2e5d1c71887aff337cf69fce283bd60ad8321ce46963e5"
  license "MIT"
  head "https://github.com/betterleaks/betterleaks.git", branch: "main"

  bottle do
    manifest_sha256 "86d3a7def8474bc926fd10c5bdfa7539af003b9b62392bf3230d1752e5f15ef2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "60e54567707e92da6a1d56ace3ae3cb0a90d1f743c3a2286151a8a5ec8828515"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "60e54567707e92da6a1d56ace3ae3cb0a90d1f743c3a2286151a8a5ec8828515"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "60e54567707e92da6a1d56ace3ae3cb0a90d1f743c3a2286151a8a5ec8828515"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0a8c639920926480d26313ec2fd80d79e45cd19753a05f1c8b6b8d22f08b4da2"
    sha256 cellar: :any,                 x86_64_linux:      "4c811deaef5960ab860fac35749071b04c1d729e3b14b6218e8aaf64b9114daa"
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
