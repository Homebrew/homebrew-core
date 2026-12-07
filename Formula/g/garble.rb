class Garble < Formula
  desc "Obfuscate Go builds"
  homepage "https://github.com/burrowers/garble"
  url "https://github.com/burrowers/garble/archive/refs/tags/v0.18.0.tar.gz"
  sha256 "56ca8f1c354eb1043c18099726c7ab7b685751d5f020434561b1676308ea9754"
  license "BSD-3-Clause"
  revision 4
  head "https://github.com/burrowers/garble.git", branch: "master"

  bottle do
    manifest_sha256 "02c12b0230d0910a44c1ababa7e0d7f5c132b0581599e55f5e3344e9731cf430"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9d6dcadda3af73e8f41cc187267fb24e9a317a7adf047f04576fcb647898744f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d6dcadda3af73e8f41cc187267fb24e9a317a7adf047f04576fcb647898744f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9d6dcadda3af73e8f41cc187267fb24e9a317a7adf047f04576fcb647898744f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9b6199ed6623a8f2dd1af800581970a2df61b760f2a2d69e18f6941e5bbd3a32"
    sha256 cellar: :any,                 x86_64_linux:      "e5f6dc61be1e6d53a9bf98cfc8caf8a1d223c55b0d191fc335d9b2dce288e47b"
  end

  # `garble` refuses to run with a newer `go` than it was built with.
  depends_on "go" => [:build, :test, :latest]

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    (testpath/"hello.go").write <<~GO
      package main

      import "fmt"

      func main() {
          fmt.Println("Hello World")
      }
    GO

    # `garble` breaks our git shim by clearing the environment.
    # Remove once git is no longer needed. See caveats:
    # https://github.com/burrowers/garble?tab=readme-ov-file#caveats
    ENV.remove "PATH", "#{HOMEBREW_SHIMS_PATH}/shared:"

    system bin/"garble", "-literals", "-tiny", "build", testpath/"hello.go"
    assert_equal "Hello World\n", shell_output("#{testpath}/hello")

    expected = <<~EOS
      Build settings:
            -buildmode exe
             -compiler gc
             -trimpath true
    EOS
    assert_match expected, shell_output("#{bin}/garble version")
  end
end
