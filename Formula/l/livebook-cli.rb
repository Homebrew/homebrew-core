class LivebookCli < Formula
  desc "Code notebooks for Elixir developers"
  homepage "https://livebook.dev"
  url "https://github.com/livebook-dev/livebook/archive/refs/tags/v0.19.12.tar.gz"
  sha256 "80bba79d9b872dbca3bc744e1cab7c6988963fe0ed872a5b17fa6670cac048bf"
  license "Apache-2.0"
  head "https://github.com/livebook-dev/livebook.git", branch: "main"

  bottle do
    manifest_sha256 "75801f7977e2d7511efb8038a1b2608a91723dd591fa1eadde4d0975a8513299"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "91898cb722434544e7b6d32777f22fce7f56b3ea727eab1974857532f86ebaaa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "412cc470d67ef9c955d6ab1e91ae3e83dafcc3a2955779c66d2d96a5a8e92b25"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f1a6899c88228cae59306415a997a5153d62fca26df976b703caf19d4a7f2a87"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fe2a5a1b2aaec251b151b2b65572a98479e263f577831956199bb3061b6c052b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f784585ca627a4284653c7c70c86ada78d844d9d8a408358579d77e43c6e645d"
  end

  depends_on "bun" => :build
  depends_on "elixir" => :build
  depends_on "erlang"

  allow_network_access! :test

  def fetch
    system "mix", "local.hex", "--force"
    system "mix", "local.rebar", "--force"
    system "mix", "deps.get", "--only", "prod"
    system "bun", "--cwd=assets", "install", "--frozen-lockfile", "--ignore-scripts"
  end

  def install
    ENV["MIX_ENV"] = "prod"
    ENV["MIX_OS_CONCURRENCY_LOCK"] = "0"
    # aws_credentials and its plugins use callbacks and catch syntax deprecated by OTP 29.
    ENV["ERL_COMPILER_OPTIONS"] = "[nowarn_deprecated_callback, nowarn_deprecated_catch]"

    system "bun", "--cwd=assets", "run", "build"
    system "mix", "escript.build"

    bin.install "livebook"
    bin.env_script_all_files libexec, LIVEBOOK_SHUTDOWN_ENABLED: "${LIVEBOOK_SHUTDOWN_ENABLED:-true}"
  end

  test do
    ENV["LIVEBOOK_TOKEN_ENABLED"] = "false"

    output_log = testpath/"out.log"
    port = free_port
    with_test_process(bin/"livebook", "server", "--port=#{port}", out: output_log.to_s) do
      output = shell_output("curl --silent --retry 5 --retry-connrefused http://localhost:#{port}")
      assert_match %r{<title>\s*Livebook\s*</title>}i, output
    end
    assert_match "[Livebook] Application running at http://localhost:#{port}/", output_log.read
  end
end
