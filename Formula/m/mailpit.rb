class Mailpit < Formula
  desc "Web and API based SMTP testing"
  homepage "https://mailpit.axllent.org/"
  url "https://github.com/axllent/mailpit/archive/refs/tags/v1.34.1.tar.gz"
  sha256 "216eeda7878a1f1a68036c443b7f8b6448315e7bdf538677e8197f5e416d6ae4"
  license "MIT"

  bottle do
    manifest_sha256 "47bafcaa958a6e2f345c40d9fdaa058642d4df91335cdfabe4756e7d267920f6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3e5395e81ee3ed83db31e49a476393d880b697fe143cda5b1473962c21b1897b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0be57cbf364553ba5fabe89a7e253d915a532aaa9d47cb70c34b13aef888cbdc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d4c0b528c0d2d7734d0c3e6499427c761a8267407541ade37c40ce63c99cc377"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f099e6104adc710a4a0d8ee33cdc2eade3c7ceab85eb460e8d8dd444fd249ae8"
    sha256 cellar: :any,                 x86_64_linux:      "00f2305ca56f7ee1ab7efb82211c58f4a5a45a3765597be62336ef27e2624f69"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
    system "npm", "install", *std_npm_args(prefix: false)
  end

  def install
    system "npm", "--offline", "run", "build"

    ldflags = "-X github.com/axllent/mailpit/config.Version=v#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"mailpit", shell_parameter_format: :cobra)
  end

  service do
    run opt_bin/"mailpit"
    keep_alive true
    log_path var/"log/mailpit.log"
    error_log_path var/"log/mailpit.log"
  end

  test do
    test_email = "wrong format message"

    output = pipe_output("#{bin}/mailpit sendmail 2>&1", test_email, 11)
    assert_match "error parsing message body: malformed header line", output

    assert_match "mailpit v#{version}", shell_output("#{bin}/mailpit version --no-release-check")
  end
end
