class Task < Formula
  desc "Feature-rich console based todo list manager"
  homepage "https://taskwarrior.org/"
  url "https://github.com/GothenburgBitFactory/taskwarrior/releases/download/v3.6.0/task-3.6.0.tar.gz"
  sha256 "2873ca80feb03ac202816d69a57f06403bf1c2d7ca082ac9f3aa06ad9f1d7a8a"
  license "MIT"
  compatibility_version 1
  head "https://github.com/GothenburgBitFactory/taskwarrior.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "a92b3bcfd2efc5764d5fd9f3a77e68dae122ef3a80727b1bc85ca4e49bd9f932"
    sha256 arm64_golden_gate: "0fbb2b6427fe61df013cdbd2cba638c372f418690f294e1839ab277d60f16e9e"
    sha256 arm64_tahoe:       "d7e35e6764dfa1aefbc8ee26c97b35f0dbe7a4c254c87d241f904f9071b1d958"
    sha256 arm64_sequoia:     "8eb7bef9f8caa0a71a72bef9931d34d6d3b0e7eefe4eb305ab4ce4eedcfd532a"
    sha256 arm64_linux:       "83e2c7cfe0837da60eb7d8d1d1c798c226ccb4d3d7e5e2887bef928759d646d6"
    sha256 x86_64_linux:      "64deb385d9039f04ef190e8d56b0d41cf17907b9fff3e9a20b5dd240be12390d"
  end

  depends_on "cmake" => :build
  depends_on "corrosion" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "libuuid"
  end

  conflicts_with "go-task", because: "both install `task` binaries"

  # Needed for CMake's `corrosion_add_cxxbridge`
  allow_network_access! :build

  def install
    system "cmake", "-S", ".", "-B", "build", "-DSYSTEM_CORROSION=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    bash_completion.install "scripts/bash/task.sh"
    zsh_completion.install "scripts/zsh/_task"
    fish_completion.install "scripts/fish/task.fish"
  end

  test do
    touch testpath/".taskrc"
    system bin/"task", "add", "Write", "a", "test"
    assert_match "Write a test", shell_output("#{bin}/task list")
  end
end
