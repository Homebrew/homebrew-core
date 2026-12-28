class Krakend < Formula
  desc "Ultra-High performance API Gateway built in Go"
  homepage "https://www.krakend.io/"
  url "https://github.com/krakend/krakend-ce/archive/refs/tags/v3.0.8.tar.gz"
  sha256 "705094755b0715039b8b459e771377cd9c2c05656d432dbf32b902d1cfc69e95"
  license "Apache-2.0"
  head "https://github.com/krakend/krakend-ce.git", branch: "master"

  bottle do
    manifest_sha256 "58a87a59b7986d1c2492d1681aa0810e03b7b90b9309f029945b98531412b225"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "465b6ed39b63f618abeaa3e3e33a9e1cf74d98030ab715b2f342d3b3dfa6c7b3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c8be66803191afb16706e919b82634dea1658ea3b6bd9a658f90031569a72408"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "79e0adfb56c30cbdd2b859e6eca2addc54cf9cd492caca6bbe237b84281feea4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e2de16cd36d7ceffd0f0dd44683d1a282da0ba21be26bd53a198e4076b12413a"
    sha256 cellar: :any,                 x86_64_linux:      "5f66e8599b84bd797bea272e82e785dc10fd843d5d374043ab150764a71caabd"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/krakend/krakend-ce/v3/pkg.Version=#{version}
      -X github.com/luraproject/lura/v3/core.KrakendVersion=#{version}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/krakend-ce"
  end

  test do
    assert_match "KrakenD Version: #{version}", shell_output("#{bin}/krakend version 2>&1")

    (testpath/"krakend_unsupported_version.json").write <<~JSON
      {
        "version": 2,
        "extra_config": {
          "github_com/devopsfaith/krakend-gologging": {
            "level": "WARNING",
            "prefix": "[KRAKEND]",
            "syslog": false,
            "stdout": true
          }
        }
      }
    JSON
    assert_match "unsupported version",
      shell_output("#{bin}/krakend check -c krakend_unsupported_version.json 2>&1", 1)

    (testpath/"krakend_bad_file.json").write <<~JSON
      {
        "version": 4,
        "bad": file
      }
    JSON
    assert_match "ERROR",
      shell_output("#{bin}/krakend check -c krakend_bad_file.json 2>&1", 1)

    (testpath/"krakend.json").write <<~JSON
      {
        "version": 4,
        "extra_config": {
          "telemetry/logging": {
            "level": "WARNING",
            "prefix": "[KRAKEND]",
            "syslog": false,
            "stdout": true
          }
        },
        "endpoints": [
          {
            "endpoint": "/test",
            "backend": [
              {
                "url_pattern": "/backend",
                "host": [
                  "http://some-host"
                ]
              }
            ]
          }
        ]
      }
    JSON
    assert_match "Syntax OK",
      shell_output("#{bin}/krakend check -c krakend.json 2>&1")
  end
end
