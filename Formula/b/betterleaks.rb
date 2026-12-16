class Betterleaks < Formula
  desc "Secrets scanner built for configurability and speed"
  homepage "https://betterleaks.com"
  url "https://github.com/betterleaks/betterleaks/archive/refs/tags/v2.0.1.tar.gz"
  sha256 "244a5467889c564aa201bf85d5843a45fd0bf37aee6149850e6852ec6a24a8a8"
  license "MIT"
  head "https://github.com/betterleaks/betterleaks.git", branch: "main"

  bottle do
    manifest_sha256 "a9050404ad3d8b5ba7a637c05d1f84a4fe224622b09f8482fe27f09c0a130afa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21842e67bb9d2a79309d834a1b8fd4f6962ea0666023589ab61d2c7c8e823349"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "21842e67bb9d2a79309d834a1b8fd4f6962ea0666023589ab61d2c7c8e823349"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "21842e67bb9d2a79309d834a1b8fd4f6962ea0666023589ab61d2c7c8e823349"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1a57c1f43d30b42394c08931e1d639b25dc7974e3cac442be12d2b5f6d48dfcf"
    sha256 cellar: :any,                 x86_64_linux:      "95c7b6fa8b843a5c3caf167083227dc3017ca73a165b096690f58a572d3d4ef6"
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
