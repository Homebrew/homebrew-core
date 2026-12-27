class Killport < Formula
  desc "Command-line tool to kill processes listening on a specific port"
  homepage "https://github.com/jkfran/killport"
  url "https://github.com/jkfran/killport/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "ca16926f7b9afd833a6590e5999e010905ca313c3d8d42ac6dc2bf0b10734a5f"
  license "MIT"

  bottle do
    manifest_sha256 "c459e440c4fad1f44d84f7ed989d82e9d25c52dd04d6a5be53bd55de917a3fd8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "845dc9773915e2f60b7845ace175c7b27d729484b238e2381bd02756bda69395"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b3b6692d4808e37101a34b1560aac29c9fb1c7b01fb647142ddd9be61c032a06"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d5d1bcadb7d45e459abf90f34abdfa1347cf23f7fa14fc948d9123f4f0bd0005"
    sha256 cellar: :any,                 arm64_linux:       "1b7c11434298213f6f4ee564d5f21a4f4ad967df1348c7e633e2eb47d55ef1d8"
    sha256 cellar: :any,                 x86_64_linux:      "d58715c988556c0a06d8584ab6a684dc516d6c22bd5335cd55c6f9f7ea99d344"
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
