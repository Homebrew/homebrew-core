class Tasksh < Formula
  desc "Shell wrapper for Taskwarrior commands"
  homepage "https://github.com/GothenburgBitFactory/taskshell"
  url "https://github.com/GothenburgBitFactory/taskshell/releases/download/v1.2.0/tasksh-1.2.0.tar.gz"
  sha256 "6e42f949bfd7fbdde4870af0e7b923114cc96c4344f82d9d924e984629e21ffd"
  license "MIT"
  revision 1
  head "https://github.com/GothenburgBitFactory/taskshell.git", branch: "master"

  livecheck do
    url "https://gothenburgbitfactory.org"
    regex(/href=.*?tasksh[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 2
    manifest_sha256 "c8ecc2b424e146a83a71a1deba509e0085805cc6922f0ecae5ba8e122bf63bf4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b835a1ec14b25c14abb0d1cf2db26417386183a9854a62ace350a3d4afdbba51"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c041060593c69c52e4763d6e58090ed445e4595bf9ac385b7063ff72985ec715"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ae73ba5f648197031f3227a4a5ce66af87d12873e76a8dab62eba55fffd99551"
    sha256 cellar: :any,                 arm64_linux:       "7a0476ff97dc836d4f18991eb3c11fcea37d9c1d12978a9363e68cbe591d7307"
    sha256 cellar: :any,                 x86_64_linux:      "c0e83dfe30402c6bb66d53590426361813e35b50c48e9a1ce102dd8a282ce1d1"
  end

  depends_on "cmake" => :build
  depends_on "task"

  on_linux do
    depends_on "readline"
  end

  deny_network_access!

  def install
    # Workaround for CMake 4 compatibility
    args = %w[-DCMAKE_POLICY_VERSION_MINIMUM=3.5]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"tasksh", "--version"
    (testpath/".taskrc").write "data.location=#{testpath}/.task\n"
    assert_match "Created task 1.", pipe_output(bin/"tasksh", "add Test Task", 0)
  end
end
