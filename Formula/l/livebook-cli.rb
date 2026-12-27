class LivebookCli < Formula
  desc "Code notebooks for Elixir developers"
  homepage "https://livebook.dev"
  url "https://github.com/livebook-dev/livebook/archive/refs/tags/v0.19.13.tar.gz"
  sha256 "1851d5609108a0e991dbdfe302f81c5e6c3bf233a455c4052161b338254fece7"
  license "Apache-2.0"
  head "https://github.com/livebook-dev/livebook.git", branch: "main"

  bottle do
    manifest_sha256 "c3b9216e68fc7b2bdc8595e4a9e7e46aad86ab301a8635b4a1a45d346d0c7713"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1203d7d16d56f4b7bdeb66bbd12694ddbbf053a9c44e5a22f484774fb7f8ad82"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ef1c5927e1a53df87abebda6c26e3dc33776130c145edcdae4862ac8e290388a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9989f7755481e4cb7ad71db4d9bbd33310e4a215b5a596751a35cd84416d6efa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5591e737c8b373163ad8ee508630f6c87527356d407157d38b54e513e913a5be"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b07b0158ddc8827d0eeca47fff66d4de348df5b54ab43464669d34af48f60de2"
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
