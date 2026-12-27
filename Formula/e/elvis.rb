class Elvis < Formula
  desc "Erlang Style Reviewer"
  homepage "https://github.com/inaka/elvis"
  url "https://github.com/inaka/elvis/archive/refs/tags/6.0.1.tar.gz"
  sha256 "f5df9d5dd9aac9830e7c3dd4a5f0fc3cbc519c139980b8b8dd4736433e98ffa1"
  license "Apache-2.0"
  head "https://github.com/inaka/elvis.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a959f5c1146a3e33c11857950c5189e01c4d957bfe8dfaf9f03dcd7ef0251a28"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b9d53ec317b16e7562497d9fb21005bc5ce7e8e0c40e86b277fafaeff2d3fc3f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0f59b046b0749bb3821c26f500c2bcc5c7d09a2c437a109d24c3b1c75aa729c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "54dc47e7c8fc03c3f1008dd9d8d3a012f97830dff3cbe0ff14331e56db7bcdc8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c63de3451b3f3d84c35727d42b441647068fabc875ca8acdaf3c10d9112d4d9d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "eb72399dcf57f8731535501cfcd63413b652ff553612698be56364ec5e05ee55"
  end

  depends_on "rebar3" => :build
  depends_on "erlang"

  deny_network_access!

  def fetch
    system "rebar3", "get-deps"
  end

  def install
    system "rebar3", "escriptize"

    bin.install "_build/default/bin/elvis"

    bash_completion.install "priv/bash_completion/elvis"
    zsh_completion.install "priv/zsh_completion/_elvis"
  end

  test do
    (testpath/"src/example.erl").write <<~ERLANG
      -module(example).

      -define(bad_macro_name, "should be upper case").
    ERLANG

    (testpath/"elvis.config").write <<~CONFIG
      [
        {config, [
          \#{
            files => ["src/*.erl"],
            ruleset => erl_files
          }
        ]},
        {output_format, parsable}
      ].
    CONFIG

    expected = <<~EOS.chomp
      At line 3, column 2, the name of macro "bad_macro_name" is not acceptable by regular expression
    EOS

    assert_match expected, shell_output("#{bin}/elvis rock", 1)
  end
end
