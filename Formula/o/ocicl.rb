class Ocicl < Formula
  desc "OCI-based ASDF system distribution and management tool for Common Lisp"
  homepage "https://github.com/ocicl/ocicl"
  url "https://github.com/ocicl/ocicl/archive/refs/tags/v2.21.0.tar.gz"
  sha256 "4ed3f547768d412f7910e3ce2d1067f8fb426a4de65094ed748078b7e59375a5"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "ab3773ac019b5f390545fde92d453b0c18bbdb6ead55a7afbf2b7e6a815f172d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "40e67e08ef7d3850cdc275bacdccb09cb0e8812ebe2f94cfc31febbe29a300d5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "77510cdcc3359ac86e423ac25953f4b21fc6742c9bfb9c3ada9c5da79c1956b9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dd97b03ec419ec603c59c9dd65a81e4ed92cacac4402b4582962f42b8e8ad133"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ee795ab25a059a02893563bebd908239dccf02e4a68dd0f13b61162f1b163c83"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f904f3666873885a02b51df241325fd41da1f59631df5aba15fb14e362cea062"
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
