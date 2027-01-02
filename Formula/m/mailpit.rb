class Mailpit < Formula
  desc "Web and API based SMTP testing"
  homepage "https://mailpit.axllent.org/"
  url "https://github.com/axllent/mailpit/archive/refs/tags/v1.35.2.tar.gz"
  sha256 "d9b289bf33c454f4f62754ba3d68095c00ca6c38f52ce8df2ee5a0e3a8fe769d"
  license "MIT"

  bottle do
    manifest_sha256 "ab82d36e6d5938b0d738bb0ab5429acc1554e7ec89d6482c3bcf0f69a4d9a157"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d005748c72913530e804be52f26f50db228eab86ffeeefc65f5363387699f32d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cb303f9e7a25e20f059a3ff2e3e55836e67fb53629877b53bce1b030f6db038a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b0d3f0362263cd60b1444e1e259ad163957c7cceae28f533ba7fa97a547de092"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ab3f47f5ee7c1d97959ca4f9c514d8f2034bca5f02fafa4c9df4974c2b8fa8c7"
    sha256 cellar: :any,                 x86_64_linux:      "3080566142e050358f04c923190a467ff11fde80dda1c0722c5634cff16d579b"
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
