class Blocky < Formula
  desc "Fast and lightweight DNS proxy as ad-blocker for local network"
  homepage "https://0xerr0r.github.io/blocky/"
  url "https://github.com/0xerr0r/blocky/archive/refs/tags/v0.38.0.tar.gz"
  sha256 "0cfe92a06572bdd8cdd0c13e513b026ea0ca697768b7ed2ba9b0628359813f14"
  license "Apache-2.0"
  head "https://github.com/0xerr0r/blocky.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c52ff64ef9b5ee9a8cdb449687a85e7662cf383042343d64454ff5ef23aa3668"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b38973486866b5a8f5bd4b8cfc316ff7ad1214d7010b2f5ce6f83d610e9f6f3e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "47ccd2cfb2a1298285a3407a61544db5414ce1951ed62ad8c500ff303f7d1bbc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0518245c392700c1b5b853f350539023bf3b1f75812e39d34dd9479928dbb6c3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "440c4c3db089b9b82118129bf73eac6f63b96de64fa1b1a0c5c63c226e54256b"
    sha256 cellar: :any,                 x86_64_linux:      "04173d02f2dea0869d30be23343644fcebbb9a4083d6b7eefc1c195fe68aa7d0"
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
