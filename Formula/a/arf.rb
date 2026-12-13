class Arf < Formula
  desc "Modern R console with syntax highlighting and fuzzy search"
  homepage "https://github.com/eitsupi/arf"
  url "https://github.com/eitsupi/arf/archive/refs/tags/v0.7.3.tar.gz"
  sha256 "773d70c69bcd066e453b65a385ae1a709cdd00114c630e420c3708e4320e2fc2"
  license "MIT"

  bottle do
    manifest_sha256 "a0b73d568edb92fdb7917cd9b81a0caa38b0e1f99fc71fff96c57d4d6c9f7454"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ec7db217efa00f71a6c3446fb63602c2b1d6f2852b99c5d28e4f161c8ba486e2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cd049671a876fbb6a3f80c6f2f4389513e8610bf5809541be3eaaf24933f6b95"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "38ac41a135d7cb6a679e6213e2a444af327214be9ca6ed5cd0cfd8eaf6b89f47"
    sha256 cellar: :any,                 arm64_linux:       "a295b9f2b8c70591a0d22c7862b5e4c07a24423b9b8a0bb6a56fe17f8319aa76"
    sha256 cellar: :any,                 x86_64_linux:      "1025d1b40d36b8aa5f0d4c0d042bf3760e88f67d6dafcd7810e84c88efeb6309"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/arf-console")

    generate_completions_from_executable(bin/"arf", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/arf --version")

    system bin/"arf", "config", "init"
    if OS.mac?
      assert_path_exists testpath/"Library/Application Support/arf/arf.toml"
    else
      assert_path_exists testpath/".config/arf/arf.toml"
    end
    system bin/"arf", "config", "check"

    assert_match "history", shell_output("#{bin}/arf history schema")
    assert_match "sessions", shell_output("#{bin}/arf ipc list")
  end
end
