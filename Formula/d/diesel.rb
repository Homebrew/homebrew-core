class Diesel < Formula
  desc "Command-line tool for Rust ORM Diesel"
  homepage "https://diesel.rs"
  url "https://static.crates.io/crates/diesel_cli/diesel_cli-2.4.1.crate"
  sha256 "6aa3ce29083dc1f429ca4b293b72781e2591dfc3abb93cdeb7cfe6fa4fc2ae08"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/diesel-rs/diesel.git", branch: "main"

  bottle do
    manifest_sha256 "e3d7e3d425ebe8ca583f36ce52ff4b4cf46d79f3c06fbecd50efcb111dcc6ca3"
    sha256 cellar: :any, arm64_golden_gate: "ca35be3efdbbc7cf3608fbe43b3ad564c611757c02dae6ca006252154a13fbc2"
    sha256 cellar: :any, arm64_tahoe:       "a10ba13b40bd09fa29ab756ee71fd5603d3cbd8090676b35fc169fbef62ff49c"
    sha256 cellar: :any, arm64_sequoia:     "f12eb1f130091a6ed89d3881ab194cd4bd8d6562a69651bd4168e93f24ceeecb"
    sha256 cellar: :any, arm64_linux:       "71ea4668a78757c47493bb1b7bfc3acbc251d19b5e45eaec1bc75a1dcce4a581"
    sha256 cellar: :any, x86_64_linux:      "4694ed4aa5506086264db4c030f554809b728285dd06633f9a96492f362eacae"
  end

  depends_on "rust" => [:build, :test]
  depends_on "libpq"
  depends_on "mariadb-connector-c"

  uses_from_macos "sqlite"

  deny_network_access!

  def fetch
    cd(build.head? ? "diesel_cli" : ".") do
      system "cargo", "generate-lockfile" if build.head?
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    system "cargo", "install", *std_cargo_args(path: build.head? ? "diesel_cli" : ".")
    generate_completions_from_executable(bin/"diesel", "completions")
  end

  test do
    ENV["DATABASE_URL"] = "db.sqlite"
    system "cargo", "init", "homebrew"
    cd "homebrew" do
      system bin/"diesel", "setup"
      assert_path_exists "db.sqlite", "SQLite database should be created"
    end
  end
end
