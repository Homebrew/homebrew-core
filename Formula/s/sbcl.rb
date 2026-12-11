class Sbcl < Formula
  desc "Steel Bank Common Lisp system"
  homepage "https://www.sbcl.org/"
  url "https://downloads.sourceforge.net/project/sbcl/sbcl/2.6.11/sbcl-2.6.11-source.tar.bz2"
  sha256 "198009fd584aa45e4a580d3f73957d50f549c4e9d98f51b08709d407ebbe634f"
  license all_of: [:public_domain, "MIT", "Xerox", "BSD-3-Clause"]
  compatibility_version 10
  head "https://git.code.sf.net/p/sbcl/sbcl.git", branch: "master"

  livecheck do
    url "https://sourceforge.net/projects/sbcl/rss?path=/sbcl"
  end

  bottle do
    manifest_sha256 "0c1ab5dab5795fc345d55109987eb62346ae4fdfe63f37232c6a7bfb1d12ae17"
    sha256 cellar: :any, arm64_golden_gate: "13af7a02f322968c178fe0f7121c4e55464f5f68d0c9173cf4a9ce1c2565b14e"
    sha256 cellar: :any, arm64_tahoe:       "6c30caa5845495ff504772c986a0b5181e3523cd7c0e2c3c6557501bd5d5fa3d"
    sha256 cellar: :any, arm64_sequoia:     "5042c055b7aeac27ff16432482e703bb2851694fa388b2cbb413ed5ba0321e52"
    sha256 cellar: :any, arm64_linux:       "439bbf8a65a5130f8f481da8d939652f362fda15e5d889329bc33a1f6e2d5edf"
    sha256 cellar: :any, x86_64_linux:      "a8e53abc4328dbab833a05391453d7a5345c1d94d0f28c13dadbc9da493243b9"
  end

  depends_on "ecl" => :build
  depends_on "zstd"

  # Stop passing raw SAPs through the arm64 fixed-args convention, which miscompiles
  # UTF-8 c-string reads and hangs multi-process dependents (e.g. acl2, fricas).
  patch do
    file "Patches/sbcl/revert-utf8-c-string-simd-regression.patch"
    type :unofficial
  end

  deny_network_access!

  def install
    # Remove non-ASCII values from environment as they cause build failures
    # More information: https://bugs.gentoo.org/show_bug.cgi?id=174702
    ENV.delete_if do |_, value|
      ascii_val = value.dup
      ascii_val.force_encoding("ASCII-8BIT") if ascii_val.respond_to? :force_encoding
      ascii_val =~ /[\x80-\xff]/n
    end

    xc_cmdline = "ecl --norc"

    args = [
      "--prefix=#{prefix}",
      "--xc-host=#{xc_cmdline}",
      "--with-sb-core-compression",
      "--with-sb-ldb",
      "--with-sb-thread",
    ]

    ENV["SBCL_MACOSX_VERSION_MIN"] = MacOS.version.to_s if OS.mac?
    system "./make.sh", *args

    ENV["INSTALL_ROOT"] = prefix
    system "sh", "install.sh"

    # Install sources
    bin.env_script_all_files libexec/"bin",
                             SBCL_SOURCE_ROOT: pkgshare/"src",
                             SBCL_HOME:        lib/"sbcl"
    pkgshare.install %w[contrib src]
    (lib/"sbcl/sbclrc").write <<~LISP
      (setf (logical-pathname-translations "SYS")
        '(("SYS:SRC;**;*.*.*" #p"#{pkgshare}/src/**/*.*")
          ("SYS:CONTRIB;**;*.*.*" #p"#{pkgshare}/contrib/**/*.*")))
    LISP
  end

  test do
    (testpath/"simple.sbcl").write <<~LISP
      (write-line (write-to-string (+ 2 2)))
    LISP
    output = shell_output("#{bin}/sbcl --script #{testpath}/simple.sbcl")
    assert_equal "4", output.strip
  end
end
