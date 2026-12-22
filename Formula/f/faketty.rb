class Faketty < Formula
  desc "Wrapper to exec a command in a pty, even if redirecting the output"
  homepage "https://github.com/dtolnay/faketty"
  url "https://static.crates.io/crates/faketty/faketty-1.0.22.crate"
  sha256 "dcc0644efae37b45ffdc558b5cacfc6df8806e959416142d6d279a72a354af5d"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/dtolnay/faketty.git", branch: "master"

  bottle do
    manifest_sha256 "a89450fcd555b8e1aa7e850378878331e019767da1b8f58d608818c61751415e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a3d8d9067c34cd3f141e81d301e9529e48aa1a13c85e9a4bc17a3cb8a61f6485"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "40062cae8d3a22e8c92e974f9881a335d48cc67d53d423e3bc1d0e576e3aed2c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "765511f8313bb2a0ba08f38feb65bc21a70fc318c60c95fcaeb4ca472d14eb54"
    sha256 cellar: :any,                 arm64_linux:       "f3f244e5e4b94b1bd9771725c1b4b1b26238493a85cbced20b8330445a4e6f29"
    sha256 cellar: :any,                 x86_64_linux:      "c93f368d36431a432d2b90170335c3b3546d2a9e3a92eedf12b0c093ea35d683"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "generate-lockfile" if build.head?
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/faketty --version")

    (testpath/"test.sh").write <<~BASH
      if [[ -t 1 ]]; then
        echo "Hello"
      fi
    BASH
    assert_match "Hello", shell_output("#{bin}/faketty bash test.sh | cat")
  end
end
