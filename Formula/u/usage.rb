class Usage < Formula
  desc "Tool for working with usage-spec CLIs"
  homepage "https://usage.jdx.dev/"
  url "https://github.com/jdx/usage/archive/refs/tags/v7.7.0.tar.gz"
  sha256 "8a9155355d227a772d281b3e2680a88c8e74fd0da429b3b2f06dcc0d0f9f38f4"
  license "MIT"
  compatibility_version 1
  head "https://github.com/jdx/usage.git", branch: "main"

  bottle do
    manifest_sha256 "65e910fb00b078d754f5576aa2e54c5347b04434b942fc8c798646b6626fc4cb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "86f6b101e6232a381b8b2a5e97cb1d9fa25e54c2774b41b40ef16a48d35b669d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d329d04f427f263f89d0f9d39eb88b638f285896617907958b6c93de533abff"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "230bfd629207ecb67d888ea01f6b712190923a5985752b4bfcc8db51bc24480d"
    sha256 cellar: :any,                 arm64_linux:       "2ba7b075b76724f13ca6e59a369b564f0a42dcb7b3cced34c427db93ae5ef85d"
    sha256 cellar: :any,                 x86_64_linux:      "4b03d3ed9022029e2c15bd0a7cc4b6ba94f3e2246ddde4f12363572d121ad909"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "cli")
    man1.install "cli/assets/usage.1"
    generate_completions_from_executable(bin/"usage", "--completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/usage --version").chomp
    assert_equal "--foo", shell_output("#{bin}/usage complete-word --spec 'flag \"--foo\"' -- --f").chomp
  end
end
