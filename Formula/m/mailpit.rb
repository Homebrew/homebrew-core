class Mailpit < Formula
  desc "Web and API based SMTP testing"
  homepage "https://mailpit.axllent.org/"
  url "https://github.com/axllent/mailpit/archive/refs/tags/v1.35.0.tar.gz"
  sha256 "879003b95c7f8b4835bab8ca0e04235f07a5d586001a1886daac6bbd0a10615b"
  license "MIT"

  bottle do
    manifest_sha256 "ef51156ccd53022c7c2fb5c8e3dc55a83f4ef4507f812c1364d5d0997c97ac71"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "deef6bed4bcdc02255ec0dba8276b9ec0809e7aea0156f08ccaa6793cabafe90"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b7411c6b15c5ba6602d3fba3bb764a887b03b4c100418a2ad40e4e43d3fddf1c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b42b449a5a7f66a3cf2d71d046b3419e11ae862c1b08a82cccaa700d47aa6a48"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "86e49612adc94482afb527667c50e11e610a0d2cdb8d1ac63517df48fdd35f0d"
    sha256 cellar: :any,                 x86_64_linux:      "9b30d774834f286f07c46f3ce84179217c309e2468dde2969a4765c6ec932e5b"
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
