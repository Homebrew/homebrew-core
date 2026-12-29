class Droast < Formula
  desc "Opinionated Dockerfile linter"
  homepage "https://github.com/immanuwell/dockerfile-roast"
  url "https://github.com/immanuwell/dockerfile-roast/archive/refs/tags/1.11.0.tar.gz"
  sha256 "d2a4d04a6b991b6bc0339da0702aaa1da1fb02cd27817ab05128b5d0eef95b03"
  license "MIT"

  bottle do
    manifest_sha256 "b1c2b0ed9aa9b1141ad09ba505b255cfc8b4d293bc249489abed5db4e9e0bd8d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "966ea41d503db1aba1b42ac45e88d85e204b8156500fbae163236e6e75b715bc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1c7c3abeebd7f0f2a52af89929f3538605523e5645cb3fc9918ca4b1323bd746"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aba667c0ea38bf19acc98f0e72ef3221b214379ef4d126deb9a46d55833c45d4"
    sha256 cellar: :any,                 arm64_linux:       "964d64cf5490cba6b7f9ff5b1e5706fb3bbd153fb0789844bb183961a38e5e72"
    sha256 cellar: :any,                 x86_64_linux:      "11b5af87c241a5c571fbd3b383664dc9b2b60ffd8a6063c1447aad08df1752ba"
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
