class Fpc < Formula
  desc "Free Pascal: multi-architecture Pascal compiler"
  homepage "https://www.freepascal.org/"
  url "https://downloads.sourceforge.net/project/freepascal/Source/3.2.4/fpc-3.2.4.source.tar.gz"
  sha256 "dc6c8ad4b89780dbf9b00e281e73f21396cc4070fdc9ba609342e3ba49d04d41"
  license "GPL-2.0-or-later"
  compatibility_version 1

  # fpc releases involve so many files that the tarball is pushed out of the
  # RSS feed and we can't rely on the SourceForge strategy.
  livecheck do
    url "https://sourceforge.net/projects/freepascal/files/Source/"
    regex(%r{href=(?:["']|.*?Source/)?v?(\d+(?:\.\d+)+)/?["' >]}i)
    strategy :page_match
  end

  bottle do
    manifest_sha256 "65ac03862259c26f9995b2a3609c45339d4ed084bc3625d69ca1c95a9d2d873f"
    sha256 cellar: :any, arm64_golden_gate: "9ad72cfa3896fdb003025817401149c8e8d88ccc246fc21a69200a78f98ffd38"
    sha256 cellar: :any, arm64_tahoe:       "05b283f10fab1a483b54430cc92c706291dba8cf9e84a1921f7cc129457cb668"
    sha256 cellar: :any, arm64_sequoia:     "68b06f6be709d4ec05f58db0f38e38f4a873bcda70eb2b7ee7dddebb35a7cfd5"
    sha256 cellar: :any, arm64_linux:       "7d02c1f469113ebc94805b30581b05b74c2e10beea8a0ad8aabfa01ea6acc787"
    sha256 cellar: :any, x86_64_linux:      "bc8302a2bcc978af7b31feae02a2818567101c171794b5ee502c26009eb556a0"
  end

  on_macos do
    depends_on "sevenzip" => :build # to extract the bootstrap dmg without `hdiutil`
  end

  # mesa is needed to test GL unit
  on_linux do
    depends_on "mesa" => :test
  end

  conflicts_with "px", because: "both install `ptop` binaries"

  resource "bootstrap" do
    on_macos do
      url "https://downloads.sourceforge.net/project/freepascal/Mac%20OS%20X/3.2.2/fpc-3.2.2.intelarm64-macosx.dmg", using: :nounzip
      sha256 "05d4510c8c887e3c68de20272abf62171aa5b2ef1eba6bce25e4c0bc41ba8b7d"
    end
    on_linux do
      on_arm do
        url "https://downloads.sourceforge.net/project/freepascal/Linux/3.2.2/fpc-3.2.2.aarch64-linux.tar"
        sha256 "b39470f9b6b5b82f50fc8680a5da37d2834f2129c65c24c5628a80894d565451"
      end
      on_intel do
        url "https://downloads.sourceforge.net/project/freepascal/Linux/3.2.2/fpc-3.2.2.x86_64-linux.tar"
        sha256 "5adac308a5534b6a76446d8311fc340747cbb7edeaacfe6b651493ff3fe31e83"
      end
    end
  end

  deny_network_access!

  def install
    fpc_bootstrap = buildpath/"bootstrap"
    compiler_name = Hardware::CPU.arm? ? "ppca64" : "ppcx64"
    fpc_compiler = fpc_bootstrap/"bin"/compiler_name

    resource("bootstrap").stage do
      if OS.mac?
        # Extract the dmg with 7zz as the sandbox does not allow `hdiutil attach`
        system "7zz", "x", "-y", Dir["*.dmg"].first
        pkg_path = "fpc-3.2.2.intelarm64-macosx/fpc-3.2.2-intelarm64-macosx.mpkg/Contents/Packages/" \
                   "fpc-3.2.2-intelarm64-macosx.pkg"
        system "pkgutil", "--expand-full", pkg_path, "contents"
        fpc_bootstrap.install Dir["contents/Payload/usr/local/*"]
      else
        arch = Hardware::CPU.arm? ? "aarch64" : Hardware::CPU.arch.to_s
        mkdir "packages"
        system "tar", "-xf", "binary.#{arch}-linux.tar", "-C", "packages"
        mkdir_p fpc_bootstrap
        Dir["packages/*.tar.gz"].each do |tarball|
          system "tar", "-xzf", tarball, "-C", fpc_bootstrap
        end

        (fpc_bootstrap/"bin").install_symlink fpc_bootstrap/"lib/fpc/3.2.2"/compiler_name
      end
    end

    # Help fpc find the startup files (crt1.o and friends)
    args = if OS.mac? && (sdk = MacOS.sdk_for_formula(self).path)
      %W[OPT="-XR#{sdk}"]
    else
      []
    end

    system "make", "build", "PP=#{fpc_compiler}", *args
    system "make", "install", "PP=#{fpc_compiler}", "PREFIX=#{prefix}"

    bin.install_symlink lib/name/version/compiler_name

    # Prevent non-executable audit warning
    rm(Dir[bin/"*.rsj"])

    # Generate a default fpc.cfg to set up unit search paths
    system bin/"fpcmkcfg", "-p", "-d", "basepath=#{lib}/fpc/#{version}", "-o", prefix/"etc/fpc.cfg"

    if OS.linux?
      # On Linux, non-executable IDE support files get built and end up in bin.
      # Put them somewhere else instead.
      (pkgshare/"ide").install Dir[bin/"*.{ans,tdf,pt}"]

      # On Linux, config path is hard-coded to #{lib/name/version/compiler_name/"../etc"}
      # (or home directory or system-level /etc, neither of which are suitable for Homebrew)
      # so link #{prefix}/etc to where it can be found.
      (lib/"fpc").install_symlink prefix/"etc"
    end
  end

  test do
    (testpath/"hello.pas").write <<~PASCAL
      program Hello;
      uses GL;
      begin
        writeln('Hello Homebrew')
      end.
    PASCAL

    system bin/"fpc", "hello.pas"
    assert_equal "Hello Homebrew", shell_output("./hello").strip
  end
end
