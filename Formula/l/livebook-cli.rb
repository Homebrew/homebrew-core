class LivebookCli < Formula
  desc "Code notebooks for Elixir developers"
  homepage "https://livebook.dev"
  url "https://github.com/livebook-dev/livebook/archive/refs/tags/v0.19.11.tar.gz"
  sha256 "924d9ff52260d8fc44fddd0629594c7f6e2e94b3265643dabbe0c039eaaf1c28"
  license "Apache-2.0"
  head "https://github.com/livebook-dev/livebook.git", branch: "main"

  bottle do
    manifest_sha256 "18fc6156dea6ba0afa72d9863ce00eea8f2a527109f45dbcd97edc8a0786e71b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8852cf1a56244cb057ca78213408aa7a286908d5561644f2e447b0fa432532c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "855ebf2ca7ee1f07a5fad8de2ea35f2c7b07d0db53d1ed2f168349cb8e0db313"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "13786c4b2b14b83f7541c9a14ac36096acf17d07c21576076229478939249ee7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5e5e3aff9a353c4041971736f2ea4fb7a794b648a46e17323e77a9dbd7858fb5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "befd34fdb21f7417dec6f1d04c43b36ea39c12c5f6af5f1fc06bb4d242e5a52b"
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
