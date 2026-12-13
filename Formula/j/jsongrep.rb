class Jsongrep < Formula
  desc "Query tool for JSON, YAML, TOML, and other structured formats"
  homepage "https://github.com/micahkepe/jsongrep"
  url "https://github.com/micahkepe/jsongrep/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "8721b6b34d658c236d91710e6f794bb7c8844f0447dde0c186e28c3ec744b82f"
  license "MIT"
  head "https://github.com/micahkepe/jsongrep.git", branch: "main"

  bottle do
    manifest_sha256 "5d3fba03305c5cb14a069ddf54e4467313e18c54b499ecc758dda6fb8c86fe0e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cdddd31fbd3ebd59d2ab900e17d1a9edbfe810d94b52ebfbcbeaf55efc90352c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "57b84bd6803e92d52db812ddade1257f9e104b7da56ffa081ba4d69cf4e5bc58"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "61fede98bcba4f9a7a5a6159266e416bb5d4527db296e96968ec3cb565e771ca"
    sha256 cellar: :any,                 arm64_linux:       "fbaba8ef3eaa7f596712f211dc8b802aca592d974acd8c92e26f830cfe429dbc"
    sha256 cellar: :any,                 x86_64_linux:      "e3ee3c32e8c610297a2eafac3435b25c948c65f562d4b7fdf4fe64ff653a2a72"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"jg", "--generate", shells: [:bash, :zsh, :fish, :pwsh])
    (man1/"jg.1").write Utils.safe_popen_read(bin/"jg", "--generate", "man")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jg --version")

    assert_equal "2\n", pipe_output("#{bin}/jg -F bar", '{"foo":1, "bar":2}')
  end
end
