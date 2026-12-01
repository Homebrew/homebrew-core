class Prek < Formula
  desc "Fast Git hook manager written in Rust, drop-in alternative to pre-commit"
  homepage "https://prek.j178.dev/"
  url "https://github.com/j178/prek/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "6a18ae8d457f465c78ad1ce5a3e7c2ea88c09bf0bb11940edb86d52cf3b7e750"
  license "MIT"
  head "https://github.com/j178/prek.git", branch: "main"

  bottle do
    manifest_sha256 "cb3cf9783ffd9f71888c39d64f2b938296ddd8a48710da796faff0b4ee1bdd48"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4a622acf6a0b001027dd4b3d7e874598b7e050571f52103a1a66471d27c69c55"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ad51cf59328a1b4e4aaeb6409a3c6dd3631cd8b7314b8ec0631198897d358009"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a1fe474d59c7ccd887920735fa19779563fb6f7412ce73d96a5c4e44da4baa79"
    sha256 cellar: :any,                 arm64_linux:       "c735783861f42332bdb80c341c42bc47a96a296d69ea2dade0cb77b7cefe38cb"
    sha256 cellar: :any,                 x86_64_linux:      "319f77db6fa51916870fae215012a7069c31399ee97503155b459afcb0706350"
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
