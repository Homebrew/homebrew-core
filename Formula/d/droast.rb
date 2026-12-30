class Droast < Formula
  desc "Opinionated Dockerfile linter"
  homepage "https://github.com/immanuwell/dockerfile-roast"
  url "https://github.com/immanuwell/dockerfile-roast/archive/refs/tags/1.12.0.tar.gz"
  sha256 "7af2e2d8c926201f10a45eddc7bab55639e8ecfc7586be0b9eacffb9f93fc8cf"
  license "MIT"

  bottle do
    manifest_sha256 "f473b916d540c92220453f49928e0d7c03f8e0c185cb3e3976f7eaf5c7584f95"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2a3fac66194cc406bfac059f3ff8313de7647ef97188becb92a9cebd3cdd2f73"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0f272e06cebed3f3c9eeadff22e54f6fd7148f301504868350e7af7efd28e7b4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4edc7ec0911c300fa2f056ae46c39fbd67c127f93204dff1965ef0effd1c5a05"
    sha256 cellar: :any,                 arm64_linux:       "9d47d987bd92b2a958d4e9c9d02bae7cb890918d73d5182d12477b4cfc7cb1a3"
    sha256 cellar: :any,                 x86_64_linux:      "dd5068bbb3132a4981716c98177f667f9285ac2347c8a8d7bc164d207b797551"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"droast", "completion")
  end

  test do
    (testpath/"Dockerfile").write <<~DOCKERFILE
      FROM alpine:3
      ENTRYPOINT ["echo", "hi"]
      ENTRYPOINT ["echo", "bye"]
    DOCKERFILE
    output = shell_output("#{bin}/droast --no-roast --format compact #{testpath}/Dockerfile", 1)
    assert_match "DF039", output
  end
end
