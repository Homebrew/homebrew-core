class Sbcl < Formula
  desc "Steel Bank Common Lisp system"
  homepage "https://www.sbcl.org/"
  url "https://downloads.sourceforge.net/project/sbcl/sbcl/2.7.0/sbcl-2.7.0-source.tar.bz2"
  sha256 "e53a19dae911fd4071368b68701766cda4891c013fcbc1cc6ae0e72bc75a0d88"
  license all_of: [:public_domain, "MIT", "Xerox", "BSD-3-Clause"]
  compatibility_version 11
  head "https://git.code.sf.net/p/sbcl/sbcl.git", branch: "master"

  livecheck do
    url "https://sourceforge.net/projects/sbcl/rss?path=/sbcl"
  end

  bottle do
    manifest_sha256 "55193a077bb675f887c1669eccda2ae772e406eb5ccf1d75910fd9c66779ebc3"
    sha256 cellar: :any, arm64_golden_gate: "6c184a3e20a5311d57bcbd3e8a0f297d2eef1cfc1b10c0a12bd37f3a1913c9c3"
    sha256 cellar: :any, arm64_tahoe:       "71db9c275c9a604aa3278f44ae7606569bbed4e814dfb76528c9ac219e567e7e"
    sha256 cellar: :any, arm64_sequoia:     "3d4fd7b26b397ca842d9a66f1995d1b48e8265e26dd8ac05f3a72c3666de7589"
    sha256 cellar: :any, arm64_linux:       "ef47dec09b47559bdec7cf471d951a20151f2dced233f958945357ecb590c704"
    sha256 cellar: :any, x86_64_linux:      "f0207cbd137bc2277b1d43b9400a3a4fe30aaf318dd4ba313fdc29372d6d72b3"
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
