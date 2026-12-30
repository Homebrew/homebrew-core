class Ocicl < Formula
  desc "OCI-based ASDF system distribution and management tool for Common Lisp"
  homepage "https://github.com/ocicl/ocicl"
  url "https://github.com/ocicl/ocicl/archive/refs/tags/v2.21.0.tar.gz"
  sha256 "4ed3f547768d412f7910e3ce2d1067f8fb426a4de65094ed748078b7e59375a5"
  license "MIT"
  revision 2

  bottle do
    manifest_sha256 "e6c5a6324846e2d5a9219064f11d89dee0964e4a9ec118d667d4a7e2cdbfc805"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ee1a7d079b9ec1da72834adb94258b6da586d69c30fcbc2d5e8baf6efb44f905"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d942a1a7911ada28691d3c6ea51846892f51aa8384f4d41dd5a2194cc7408bc1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8f92284babf898547ca39bb36d482f69b81a9954618123b22567d02c8f5f2d6a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7eda784fc8fd08ff6ea8676461b037662944f3b149d4e9e177a8ddf49a9b1918"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "07a12e1ce34e2d6b1a44bec32d7440c8a3a5d973cebe0931dd0f9ee90a3f4ad2"
  end

  depends_on "sbcl"
  depends_on "zstd"

  allow_network_access! :test

  def install
    mkdir_p [libexec, bin]

    # ocicl's setup.lisp generates an executable that is the binding
    # of the sbcl executable to the ocicl image core.  Unfortunately,
    # on Linux, homebrew somehow manipulates the resulting ELF file in
    # such a way that the sbcl part of the binary can't find the image
    # cores.  For this reason, we are generating our own image core as
    # a separate file and loading it at runtime.
    system "sbcl", "--dynamic-space-size", "3072", "--no-userinit",
           "--eval", "(load \"runtime/asdf.lisp\")", "--eval", <<~LISP
             (progn
               (asdf:initialize-source-registry
                 (list :source-registry
                       :inherit-configuration (list :tree (uiop:getcwd))))
               (asdf:load-system :ocicl)
               (asdf:clear-source-registry)
               (sb-ext:save-lisp-and-die "#{libexec}/ocicl.core"))
           LISP

    # Write a shell script to wrap ocicl
    (bin/"ocicl").write <<~LISP
      #!/usr/bin/env -S sbcl --core #{libexec}/ocicl.core --script
      (uiop:restore-image)
      (ocicl:main)
    LISP
  end

  test do
    # Parallel ghcr.io downloads get reset on CI runners, and 2.20.0 fails the install on any download error
    ENV["OCICL_DOWNLOAD_CONCURRENCY"] = "1"
    ENV["OCICL_HTTP_RETRIES"] = "5"
    # Install a system with a single dependency to keep the number of ghcr.io downloads small
    system bin/"ocicl", "install", "flexi-streams"
    assert_match "trivial-gray-streams", (testpath/"ocicl.csv").read

    version_files = testpath.glob("ocicl/flexi-streams-*/_00_OCICL_VERSION")
    assert_equal 1, version_files.length, "Expected exactly one _00_OCICL_VERSION file"

    (testpath/"init.lisp").write shell_output("#{bin}/ocicl setup")
    output = shell_output "sbcl --noinform --non-interactive --load init.lisp " \
                          "--eval '(asdf:load-system :flexi-streams)' " \
                          "--eval '(princ (flexi-streams:octets-to-string " \
                          "(flexi-streams:string-to-octets \"Homebrew\" :external-format :utf-16le) " \
                          ":external-format :utf-16le))'"
    assert_match "Homebrew", output
  end
end
