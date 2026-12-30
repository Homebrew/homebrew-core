class Txr < Formula
  desc "Lisp-like programming language for convenient data munging"
  homepage "https://www.nongnu.org/txr/"
  url "https://www.kylheku.com/cgit/txr/snapshot/txr-307.tar.bz2"
  sha256 "9af46e280080397365c5b90057cac5693e03d0d186d33581df636462d2320f84"
  license "BSD-2-Clause"

  livecheck do
    url "https://www.kylheku.com/cgit/txr"
    regex(/href=.*?txr[._-]v?(\d+(?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "24a9071020d0516bcebb55c4c35cd6e432335b4f68d9ddcc8af1a9466a21720a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a7a25b9c4a786b762166dac809b0715a257c831719bf7447be5f4d897a036c84"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4adc50727efd0f0c40bda0839673d580392bd8b6d62d2bb6ba20df776461291e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2dc07ee6deda3455c8be90d66702e3178db2025a90106a257cee7fe1a3a950b6"
    sha256 cellar: :any,                 arm64_linux:       "2e1c99ddd5e4d9a6e5a2e9ffe9cb3cd6aead4707d820ba9cb8a4f7f544215d9d"
    sha256 cellar: :any,                 x86_64_linux:      "e9b74449dd769a04f848e4e59302693d209446e4854fe2f9739c76fc9aec2fb1"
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
