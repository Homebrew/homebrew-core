class Blocky < Formula
  desc "Fast and lightweight DNS proxy as ad-blocker for local network"
  homepage "https://0xerr0r.github.io/blocky/"
  url "https://github.com/0xerr0r/blocky/archive/refs/tags/v0.39.0.tar.gz"
  sha256 "84acd99bbc2badbdadf075974dda4d3f9ecd3cd1253cd93bd31a8e4d8b6ba36e"
  license "Apache-2.0"
  head "https://github.com/0xerr0r/blocky.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0ebd3b6b96e41c76d46661cd62795079b0ed4bb3cec1010d475a2c997677c505"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "153e7ac4574b39e288342588bc23be974fd1f2eda652e7659749c5c0d27a0770"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f1ad3b4beaa589748b2c7a88595cc6eabf43455bc9cebabd39b12d6d6f8c8248"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a41ccbcc96f61f1ab53e59d0b11e6a860a11d127b3f644b540d7b6fde65f9813"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e4f903fff65a55ad100e9a2b46f76f0cb69fea55fff49dbbb383fb98dd7c25e1"
    sha256 cellar: :any,                 x86_64_linux:      "61d5a86b995656c69280baa6b9c3613db2fedb3b232aacf1f5c99fdb9d6c3ff1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/0xERR0R/blocky/util.Version=#{version}
      -X github.com/0xERR0R/blocky/util.BuildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: sbin/"blocky")

    pkgetc.install "docs/config.yml"

    generate_completions_from_executable(sbin/"blocky", shell_parameter_format: :cobra)
  end

  service do
    run [opt_sbin/"blocky", "--config", etc/"blocky/config.yml"]
    keep_alive true
    require_root true
  end

  test do
    # client
    assert_match "Version: #{version}", shell_output("#{sbin}/blocky version")

    # server
    assert_match "NOT OK", shell_output("#{sbin}/blocky healthcheck", 1)
  end
end
