class Krakend < Formula
  desc "Ultra-High performance API Gateway built in Go"
  homepage "https://www.krakend.io/"
  url "https://github.com/krakend/krakend-ce/archive/refs/tags/v3.0.7.tar.gz"
  sha256 "6050d17af00c2c11207eeb7ab8bc430e9c82366144d055ee590b69327b11b3a4"
  license "Apache-2.0"
  head "https://github.com/krakend/krakend-ce.git", branch: "master"

  bottle do
    manifest_sha256 "1a70d41ad11a8ac575ae99cecc73dda47b82ed100c381f8c71d1a2cf7983ac13"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "45f088dbda77a4a22a261f9a16456c513f81bd8c8383dd08b8cb8f5129677252"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9e0343940168bab3f577184f986c32ae8dabb4c199eb4e0ba5cd9b350d629cd5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "46c912577551e0da96de9d6de4113df839d0038ecb89b72599bcf5d238684a5f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "32d6c30b055143c3f26496c39a5bb7942747487099a35d20be2a8148704e95b1"
    sha256 cellar: :any,                 x86_64_linux:      "89e39f1aa76f7c24617663eea08791227becc6460c41e65d5c85ae04b3f874e0"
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
