class Atuin < Formula
  desc "Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh/"
  url "https://github.com/atuinsh/atuin/releases/download/v18.27.0/source.tar.gz"
  sha256 "651c85e071d5cb0c49ec30b2b52b79b166a7d3e7d1693662fadd16ad9ada913a"
  license "MIT"
  head "https://github.com/atuinsh/atuin.git", branch: "main"

  bottle do
    manifest_sha256 "8eed7780cf084f0afad4a0102cefdc0fe918906e6f17daa970a30caa101007fe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a740f6fd7850cad2c0507c628c1bb700e76e582efe6671e12d77098cd86c68b7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "009fe8cdc2a7af94d6f2c4f257f27af131d03c9e9af65dbc67de06a4191455d4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d28b012f4fdda550a6be67396e73d85ae5c9dcc04d6e2322635ca74468bf8c88"
    sha256 cellar: :any,                 arm64_linux:       "f76b5be1a81f12ee8c7174a19fe71cc04c3ee588eb835fbd1d68590d6991ea13"
    sha256 cellar: :any,                 x86_64_linux:      "7e9f119aa52382a2e139dad2541574007acf5e976280e31d3ceb9eebea31df95"
  end

  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/atuin")

    generate_completions_from_executable(bin/"atuin", "gen-completion", "--shell",
                                                      shells: [:bash, :zsh, :fish, :pwsh])
  end

  service do
    run [opt_bin/"atuin", "daemon", "start"]
    keep_alive true
    log_path var/"log/atuin.log"
    error_log_path var/"log/atuin.log"
  end

  test do
    # or `atuin init zsh` to setup the `ATUIN_SESSION`
    ENV["ATUIN_SESSION"] = "random"
    assert_match "autoload -U add-zsh-hook", shell_output("#{bin}/atuin init zsh")
    assert shell_output("#{bin}/atuin history list").blank?
  end
end
