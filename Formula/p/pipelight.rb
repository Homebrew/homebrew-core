class Pipelight < Formula
  desc "Self-hosted, lightweight CI/CD pipelines for small projects via CLI"
  # Original domain `pipelight.dev` is expired
  homepage "https://github.com/crocuda/pipelight"
  license "GPL-2.0-only"
  head "https://github.com/crocuda/pipelight.git", branch: "master"

  stable do
    url "https://github.com/crocuda/pipelight/archive/refs/tags/v0.10.0.tar.gz"
    sha256 "8d3862757e5e91c19c9a8528a6e98a2f86c824a4529d52c320ebc7eee0135d43"

    patch do
      url "https://github.com/crocuda/pipelight/commit/6cd06a5c966726b4ea2d6748c2b5674325fb79ee.patch?full_index=1"
      sha256 "84a0dc2e36b03b5022aa41b36014e2f721ce3477d57872fe204963055579560e"
      type :backport
      resolves "https://github.com/crocuda/pipelight/pull/33"
    end
  end

  bottle do
    manifest_sha256 "3525250121075b2133dccb75cb76c73e910274bf2542431ae8a1e3549de79846"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "281699e218841c969e4d6461ff9ebf34700bc0ca5ed99926d99709a270082888"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9decdd34701f05d8da607c6246a21f895971966a1794c6ee1bb96497d8d5e1cd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "96adf14db27651fe99ec9078aa498d9ab44bbee167181e28ef3f2e618936983f"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "21227916e98d2e5abc4efc7ae84c4eef1e19ee0cdc5fb80e9e72bbed7fd14253"
    sha256 cellar: :any_skip_relocation, arm64_ventura:     "41fa397d45714a97f19f9b0993a12b064cd66052751fa8a9c1d9bd78b9f1cdfd"
    sha256 cellar: :any_skip_relocation, sonoma:            "9538539a6b67e33d5db97fc883d0833661b6995b6174e380759beb75b732fe2d"
    sha256 cellar: :any_skip_relocation, ventura:           "49ac565299b8f5d08ead5b65eb27548b4c2fe993bf2121115e3c13efb5267fcc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ee9c9c17ff2793a195f554a654f53bf342ffe7f8f833aae9fef01d371bcec1a4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "46123e6bfd89ff6ad47c942c4c8ced3b26ba3dabe51969e42419c99c16804b40"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    inreplace "cli/Cargo.toml", "version = \"0.0.0\"", "version = \"#{version}\"" if build.stable?

    system "cargo", "install", *std_cargo_args(path: "pipelight")

    bash_completion.install "autocompletion/pipelight.bash" => "pipelight"
    fish_completion.install "autocompletion/pipelight.fish"
    zsh_completion.install "autocompletion/_pipelight"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pipelight --version")

    # /opt/homebrew/Cellar/pipelight/0.10.0/bin/pipelight init --template yaml
    system bin/"pipelight", "init", "--template", "yaml"
    assert_equal <<~YAML, (testpath/"pipelight.yaml").read
      pipelines:
        - name: example
          steps:
            - name: first
              commands:
                - ls
                - pwd
            - name: second
              commands:
                - ls
                - pwd
    YAML

    assert_match "example", shell_output("#{bin}/pipelight ls")

    system bin/"pipelight", "run", "example"
  end
end
