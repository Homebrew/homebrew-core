class Killport < Formula
  desc "Command-line tool to kill processes listening on a specific port"
  homepage "https://github.com/jkfran/killport"
  url "https://github.com/jkfran/killport/archive/refs/tags/v2.0.3.tar.gz"
  sha256 "ab3cc605e30b09ad8f95b5ccb3fd01fe8c5c35db16f5c684821311dbeabd9e12"
  license "MIT"

  bottle do
    manifest_sha256 "1bf564b14ace3f5c2024af40871c69eb3126c715d0c4612cda75009827691fe2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "20a28f7b1a56549015b1a9fbd2f7eab35902c3013d26e0f35724e26d9fa0a237"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a62a568d39400a4bb2209c925a44eaccb8ea699e1d83108adb5bf45c62f78f75"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "61b1848872b536a55075c4b203e9ea4125d5b8abb1d7de844e3f1cca4dfd87ef"
    sha256 cellar: :any,                 arm64_linux:       "8f1d503aed794d75728b0a2dbdd935c59864361b0af90b3cfd413b93452ff615"
    sha256 cellar: :any,                 x86_64_linux:      "8eed3968903359c52a850ad835f461f270b79dec15fcdf85266f2468f9e21b4b"
  end

  depends_on "rust" => :build

  # `test do` block binds a local port.
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    out_dir = Pathname.glob("target/release/**/killport.1").first.dirname.parent
    man1.install "#{out_dir}/man/killport.1"
    bash_completion.install "#{out_dir}/completions/killport.bash" => "killport"
    zsh_completion.install "#{out_dir}/completions/_killport"
    fish_completion.install "#{out_dir}/completions/killport.fish"
  end

  test do
    port = free_port
    shell_output("#{bin}/killport #{port}", 2)
  end
end
