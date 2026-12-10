class Odinfmt < Formula
  desc "Formatter for The Odin Programming Language"
  homepage "https://github.com/DanielGavin/ols"
  url "https://github.com/DanielGavin/ols/archive/refs/tags/dev-2026-12.tar.gz"
  sha256 "c7f41c95bdd9ffe6b03391a785d49280352ef726285c94bc460ca68d58840850"
  license "MIT"

  bottle do
    manifest_sha256 "d68f9df61ff1ca876b81e18fe821c60464ad859126522a233c77c1d48838c8cd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "22c8800cce4cc4e574ed7514ae1e394ac3335422481f3d2a39d6b9463a5716a8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e2342d964dfc3de57db2744d76b7c1142e931fb999e7570d6ab815be05777858"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a437288466169bb161f588fc4e399cfe225fcaa71c0e0a32b434351e0be0b603"
    sha256 cellar: :any,                 arm64_linux:       "93b41bb9f9da917de631be3421458353fadbc0e327b0502131ab439165290def"
    sha256 cellar: :any,                 x86_64_linux:      "1a8b67baf09ddb6dd7d50724ac1f7c09b3cd95e78b156ffe7b743d95e7e09d30"
  end

  depends_on "odin" => :build

  deny_network_access!

  def install
    args = %w[
      -out:odinfmt
      -collection:src=src
      -o:speed
      -file
    ]
    # Odin defaults to x86-64-v2, which is newer than Homebrew's oldest supported x86_64 CPU
    args << "-microarch:#{ENV.effective_arch}" if Hardware::CPU.intel?
    system "odin", "build", "tools/odinfmt/main.odin", *args

    bin.install "odinfmt"
  end

  test do
    input = <<~ODIN
        package main

        import "core:fmt"

      main :: proc() {
      fmt.println("Hellope!")
      }
    ODIN

    expected = <<~ODIN
      package main

      import "core:fmt"

      main :: proc() {
      \tfmt.println("Hellope!")
      }
    ODIN

    (testpath/"hello.odin").write(input)
    output = shell_output("#{bin}/odinfmt hello.odin")
    assert_equal expected, output
  end
end
