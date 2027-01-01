class Stuffbin < Formula
  desc "Compress and embed static files and assets into Go binaries"
  homepage "https://github.com/knadh/stuffbin"
  url "https://github.com/knadh/stuffbin/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "2b38ef2b57f9bc1d4ea8fb0c1dc32da1cb941147dd33d8bfea3d9e1f78a071a8"
  license "MIT"
  head "https://github.com/knadh/stuffbin.git", branch: "master"

  bottle do
    manifest_sha256 "0f31229a2c376c894a10525d33d688185fc3a01b3e7a79d5e7f6d2ce4493a0cc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "339b5ed1e413702b30756839bfd1d044847f8dc5ba7900cc32dfb16075d344ec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "339b5ed1e413702b30756839bfd1d044847f8dc5ba7900cc32dfb16075d344ec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "339b5ed1e413702b30756839bfd1d044847f8dc5ba7900cc32dfb16075d344ec"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1e230a616e7fc37d00efd5cafc7219fba2f38f609429812638a3ed41e7c03881"
    sha256 cellar: :any,                 x86_64_linux:      "4032dafa38ee32f91986c47fd0eedd3aedb9ef2e32cbe0d98f95e0dfc7624cd1"
  end

  depends_on "go" => [:build, :test]

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./stuffbin"
  end

  test do
    mkdir "brewtest" do
      system "go", "mod", "init", "brewtest"
      system "go", "get", "github.com/knadh/stuffbin"

      (testpath/"brewtest/foo.txt").write "brewfoo"
      (testpath/"brewtest/main.go").write <<~GO
        package main

        import (
          "log"
          "os"

          "github.com/knadh/stuffbin"
        )

        func main() {
          path, _ := os.Executable()
          fs, _ := stuffbin.UnStuff(path)
          f, _ := fs.Get("foo.txt")
          log.Println("foo.txt =", string(f.ReadBytes()))
        }
      GO

      system "go", "build", "."
      output = shell_output("#{bin}/stuffbin -a stuff -in brewtest -out brewtest2 foo.txt")
      assert_match "stuffing complete.", output
      assert_match "foo.txt = brewfoo", shell_output("#{testpath}/brewtest/brewtest2 2>&1")

      output = shell_output("#{bin}/stuffbin -a id -in brewtest2")
      assert_match "brewtest2: stuffbin", output
      assert_match "/foo.txt", output
    end
  end
end
