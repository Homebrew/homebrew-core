class Prek < Formula
  desc "Fast Git hook manager written in Rust, drop-in alternative to pre-commit"
  homepage "https://prek.j178.dev/"
  url "https://github.com/j178/prek/archive/refs/tags/v0.6.1.tar.gz"
  sha256 "fcd17ad7f9acbaeb6053153f394ce161d53a266157fb859be03fc0a397cb11ee"
  license "MIT"
  head "https://github.com/j178/prek.git", branch: "main"

  bottle do
    manifest_sha256 "356e651ca1d3556599feb0459673b0f9919780d77a1d711613c4ba98f5f167a5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "846dae1326d8fea64d9a5f4cd55c4984fc0aca2ba738c8afe3755b7a27a57b1e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "72d0c2c4f1e74a07eda0078de1e8163866306364f85eab2fa99f55554c488405"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "99b016e21ccc239a2245e14619718644888569eef3e93a87cc8623e33fed7ee8"
    sha256 cellar: :any,                 arm64_linux:       "97c634650d8102e3eb9d8252f80053264833d04414fed04c7a021d8508c27987"
    sha256 cellar: :any,                 x86_64_linux:      "880b2bdc88a010e01bb75ffa8da73dc22f25e8d030f4b00a61e36ab007f34440"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["PREK_COMMIT_HASH"] = ENV["PREK_COMMIT_SHORT_HASH"] = tap.user
    ENV["PREK_COMMIT_DATE"] = time.strftime("%F")
    system "cargo", "install", *std_cargo_args(path: "crates/prek")
    generate_completions_from_executable(bin/"prek", shell_parameter_format: :clap)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/prek --version")

    output = shell_output("#{bin}/prek sample-config")
    assert_match "See https://prek.j178.dev for more information", output
  end
end
