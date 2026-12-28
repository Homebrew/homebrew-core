class Rebar3 < Formula
  desc "Erlang build tool"
  homepage "https://rebar3.org"
  url "https://github.com/erlang/rebar3/archive/refs/tags/3.28.1.tar.gz"
  sha256 "6f2200d770da84ddd9fee1509d5a0530179e69d286e2ac2b5fa21fbf88ec6ba7"
  license "Apache-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2e4b81e18f19c2b709e983cf71c539ca6e3a6a1f4847e00b557532851a41d723"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b4e422a7f41bd27cd324cea5c8d8c6e09eae42f929cc23e8c1e1d46f01d4860f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "949d32a14b575f94857cc7931312ffdcfa64cbeac8500f1e0277626e62bbf853"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "481044efa07f80d31b086770ddbeba3f2f8afa633d896c84bbc0b19a6f7a36af"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "aa87b510deaf1dd1d0f09ad7427ade4e1cfb52e988e4f5e997167419b1406ee0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c660dfba271980ee63c06e10d560f2e94c869ec688ece776c70e36d16976dc71"
  end

  depends_on "erlang@27" => [:build, :test]
  depends_on "erlang" => :test

  deny_network_access!

  def install
    erlang_build_dep = deps("erlang").build.first&.to_formula
    odie "Could not find build-time erlang!" if erlang_build_dep.blank?

    # To guarantee compatibility with various erlang versions, build with an older erlang.
    # We want to use `erlang@#{x-2}` where x is the major version of the `erlang` formula.
    build_erlang_version = erlang_build_dep.version.major.to_i
    wanted_erlang_version = Formula["erlang"].version.major.to_i - 2
    if wanted_erlang_version != build_erlang_version
      odie "This formula should be built with `erlang@#{wanted_erlang_version}`"
    end

    # Ensure we're building with versioned `erlang`
    ENV.remove "PATH", "#{formula_opt_bin("erlang")}:"
    system "./bootstrap"
    bin.install "rebar3"

    bash_completion.install "apps/rebar/priv/shell-completion/bash/rebar3"
    zsh_completion.install "apps/rebar/priv/shell-completion/zsh/_rebar3"
    fish_completion.install "apps/rebar/priv/shell-completion/fish/rebar3.fish"
  end

  test do
    deps("erlang").each do |dep|
      erlang = dep.to_formula
      with_env(PATH: "#{erlang.opt_bin}:#{ENV["PATH"]}") do
        assert_match "OTP #{erlang.version.major}", shell_output("#{bin}/rebar3 --version")
      end
    end
  end
end
