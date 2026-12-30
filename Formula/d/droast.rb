class Droast < Formula
  desc "Opinionated Dockerfile linter"
  homepage "https://github.com/immanuwell/dockerfile-roast"
  url "https://github.com/immanuwell/dockerfile-roast/archive/refs/tags/1.11.0.tar.gz"
  sha256 "d2a4d04a6b991b6bc0339da0702aaa1da1fb02cd27817ab05128b5d0eef95b03"
  license "MIT"

  bottle do
    manifest_sha256 "05a4cac7492a1bef2e39eb0364a941a733d704f9946b9147a2fbeade6f40d190"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7990df852e68be56142c150a7bbc494fcd5b07d69805bb50dda1b89658311d05"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c122bd43f7667a49fbb66f64c36066274480dfed344407f9702fe7c34182a77"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4d455f40c24baa347bcea4ee2e056bc1d27ac4f41f613a6cc0277c33ac7c3cf0"
    sha256 cellar: :any,                 arm64_linux:       "af9fae133d987aaeb075874774817925f6d68320cff005cc556c45145f1b652a"
    sha256 cellar: :any,                 x86_64_linux:      "ee75e6854ca1917b671c86f5aa192d580e7c118b3c857a77df17d423f229c911"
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
