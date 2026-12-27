class Killport < Formula
  desc "Command-line tool to kill processes listening on a specific port"
  homepage "https://github.com/jkfran/killport"
  url "https://github.com/jkfran/killport/archive/refs/tags/v2.0.4.tar.gz"
  sha256 "cd0027e76015e2ce8fceebe6dee1dd711cabc752f13e03470697da0faa8b972b"
  license "MIT"

  bottle do
    manifest_sha256 "069284e3d6eb84bc3e8d199327119b109a601110fe1fd78994d5bd6c4d1cb17e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "715038e0fe46c81bb3f73f08b967d074d4be779686515613c8409587c978c48d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c70d55ab98f0249acd9b3f1c9f7b612c39cadebc08d685cdc616ba9d4d996246"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f30ffef3cb33f463c92529b931b8b3cd0e955407d56c182d20e0cde577cd172c"
    sha256 cellar: :any,                 arm64_linux:       "baac742522922a818203150ffd71f45b6d90cd67a1745ab299797aa1115b77c9"
    sha256 cellar: :any,                 x86_64_linux:      "fd12f5922899e46f9a6519e426088c52c0db5fe740994d0979356008b29a8f48"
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
