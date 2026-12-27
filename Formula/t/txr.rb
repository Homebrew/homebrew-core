class Txr < Formula
  desc "Lisp-like programming language for convenient data munging"
  homepage "https://www.nongnu.org/txr/"
  url "https://www.kylheku.com/cgit/txr/snapshot/txr-306.tar.bz2"
  sha256 "367597601ff5e26b8469d64dcaf098dbabaf2078385c0fe84f24ab4441b3d145"
  license "BSD-2-Clause"

  livecheck do
    url "https://www.kylheku.com/cgit/txr"
    regex(/href=.*?txr[._-]v?(\d+(?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "754f2889c2b6ef5ea4f08b4f4b49c37c283e7e51a6496ef357698a1f6763c1c4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f01ccc583f3f4bc43f5ce4554e7c2abdbd033dd11b36b83ff8753b8f2b6cce28"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "720960cdb11147c498419d14dd52ff0b806cb4557c7f5464dc96797ef9fc2ce8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0a96a2634ab1a5e38478e3c56653c52dca71b980dbdca27587554c5dc0ad5bd0"
    sha256 cellar: :any,                 arm64_linux:       "c9fa9badaebedf85112795beb31901f29f5d3194d14ca7dc5d85dc5d812946cf"
    sha256 cellar: :any,                 x86_64_linux:      "31e88794008aad07e07d0ca9112ead0e2b1a759dacdfd99b09c2de8f625c44d3"
  end

  depends_on "pkgconf" => :build

  uses_from_macos "bison" => :build
  uses_from_macos "cpio" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "libffi"
  uses_from_macos "libxcrypt"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # tests/014/socket-basic.tl needs to bind socket
  allow_network_access! :test

  def install
    # FIXME: We need to bypass the compiler shim to work around `-mbranch-protection=standard`
    # (specifically pac-ret) causing tests/012/compile.tl to fail with an illegal instruction
    if OS.linux? && Hardware::CPU.arm64?
      ENV["CC"] = DevelopmentTools.locate(ENV.cc)
      ENV.append_to_cflags ENV["HOMEBREW_OPTFLAGS"] if ENV["HOMEBREW_OPTFLAGS"]
      ENV.append "CPPFLAGS", "-mbranch-protection=bti"
    end

    # FIXME: Workaround to avoid the compiler shim suppressing warnings needed during configure.
    # Existing shim logic only works for autotools configure scripts where `as_nl` is used.
    with_env(as_nl: "\n") do
      system "./configure", "--no-debug-flags", "--prefix=#{prefix}"
    end
    system "make", "VERBOSE=1"
    system "make", "install"
    (share/"vim/vimfiles/syntax").install Dir["*.vim"]
    Utils::Gzip.compress(*man1.glob("*.1"))

    # Defer tests to avoid network access. When compressed, adds ~150kB
    system "make", "install-tests"
    system "tar", "-czf", pkgshare/"tests.tar.gz", "-C", pkgshare, "tests"
    rm_r(pkgshare/"tests")
  end

  test do
    assert_equal "3", shell_output("#{bin}/txr -p '(+ 1 2)'").chomp
    # Run tests as upstream has gotten reports of broken TXR in Homebrew.
    system "tar", "-xzf", pkgshare/"tests.tar.gz"
    system "./tests/run.sh"
  end
end
