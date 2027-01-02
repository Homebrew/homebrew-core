class Txr < Formula
  desc "Lisp-like programming language for convenient data munging"
  homepage "https://www.nongnu.org/txr/"
  url "https://www.kylheku.com/cgit/txr/snapshot/txr-308.tar.bz2"
  sha256 "31b49c055297c9286639a13c6758220f8d13139d599d7e56b00a86ebfcccdcc3"
  license "BSD-2-Clause"

  livecheck do
    url "https://www.kylheku.com/cgit/txr"
    regex(/href=.*?txr[._-]v?(\d+(?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "af56cada12e52034e87cc552350a04cd1e5dfb22a9416c7a0386ace02f95090c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c3c49e2c280ac76470b1fd65bf3a3d56f5ed5853404ef4ad6618bbade413962f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "df414211a42db53043b48a53cd92fc83d17908f45a9576ec1f02d6d1a72ec879"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8e0845c4bf49e8692b74826f4bf85c135355d3d438cd79e546ee50fe6a7bdf4d"
    sha256 cellar: :any,                 arm64_linux:       "a3aa73adf8726047a29fa20457c0cca732fafbebda58f2348ba36ebce98c026c"
    sha256 cellar: :any,                 x86_64_linux:      "25c267da0f445afed126c98f832ee53572d00bf5d3095dcadf8c4dbac9994c92"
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
