class Chisel < Formula
  desc "Collection of LLDB commands to assist debugging iOS apps"
  homepage "https://github.com/meta/chisel"
  url "https://github.com/meta/chisel/archive/refs/tags/2.0.1.tar.gz"
  sha256 "6f019d5e7ab5eb06542a9eccbbe29e7d26165d3676828a32e143575ff102d5f9"
  license "MIT"
  head "https://github.com/meta/chisel.git", branch: "main"

  bottle do
    rebuild 2
    manifest_sha256 "9fcc4f49b6d9f392634b2c6edc60edba80ccae934a3d250b4ec904460eb0f4b9"
    sha256 cellar: :any, arm64_golden_gate: "93f0c47abd4d8c7c8cce7f4a7e0f91d79d1bbc441350089f5d73002fb7003de9"
    sha256 cellar: :any, arm64_tahoe:       "fe510b035d336a54f0b758250acac436a339ac82383c244edc9d540c7b061de4"
    sha256 cellar: :any, arm64_sequoia:     "d38be4b9a657e9fec9156b979a866329ab712fc14926b6527bd73c307afc2f3f"
  end

  depends_on xcode: :build
  depends_on :macos

  deny_network_access!

  def install
    libexec.install Dir["*.py", "commands"]

    # == LD_DYLIB_INSTALL_NAME Explanation ==
    # Brew will update binaries to ensure their internal paths are usable, but
    # modifying a code signed binary will invalidate the signature. To prevent
    # broken signing, this build specifies the target install name up front,
    # in which case brew doesn't perform its modifications.
    ld_dylib_install_name = opt_prefix/"lib/Chisel.framework/Chisel"

    # Xcode 27 rejects the project's iOS 10.1 deployment target, older Xcode clamps it silently
    xcodebuild "-arch", Hardware::CPU.arch,
               "-project", "Chisel/Chisel.xcodeproj",
               "-scheme", "Chisel",
               "-configuration", "Release",
               "-sdk", "iphonesimulator",
               *("IPHONEOS_DEPLOYMENT_TARGET=15.0" if MacOS::Xcode.version >= 27),
               "LD_DYLIB_INSTALL_NAME=#{ld_dylib_install_name}",
               "DSTROOT=#{prefix}",
               "INSTALL_PATH=/lib",
               "install"
  end

  def caveats
    <<~EOS
      Add the following line to ~/.lldbinit to load chisel when Xcode launches:
        command script import #{opt_libexec}/fbchisellldb.py
    EOS
  end

  test do
    system "/usr/bin/codesign", "--verify", lib/"Chisel.framework"

    ENV["PYTHONPATH"] = Utils.safe_popen_read("/usr/bin/lldb", "--python-path").chomp
    # This *must* be `/usr/bin/python3`. `fbchisellldb.py` does `import lldb`,
    # which will segfault if imported with a Python that does not match `/usr/bin/lldb`.
    system "/usr/bin/python3", libexec/"fbchisellldb.py"
  end
end
