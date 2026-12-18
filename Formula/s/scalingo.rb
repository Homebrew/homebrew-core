class Scalingo < Formula
  desc "CLI for working with Scalingo's PaaS"
  homepage "https://doc.scalingo.com/cli"
  url "https://github.com/Scalingo/cli/archive/refs/tags/1.54.0.tar.gz"
  sha256 "c5e113edcd273d3c5fd84c8114dff09ad3b4f7b7775cde1d74dec9ef7d30054e"
  license "BSD-4-Clause"

  bottle do
    manifest_sha256 "190fdbcac6a035535fb9a4aab66b1c029af909e1f0f7cc9d5a80c2b0203345cb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6e4881cdba9b9ef940e096e4516daedda36079673dc2481676127c61f19c5e25"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6e4881cdba9b9ef940e096e4516daedda36079673dc2481676127c61f19c5e25"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6e4881cdba9b9ef940e096e4516daedda36079673dc2481676127c61f19c5e25"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "19663f2c031b306c48c9a8072d33c2ee27a6f41bfb6a6b7183cca447cc1fce62"
    sha256 cellar: :any,                 x86_64_linux:      "9745ae5955e079cb84859b85d6cbb493cf12530e1666c46bb07aaaedd2191949"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "scalingo/main.go"

    bash_completion.install "cmd/autocomplete/scripts/scalingo_complete.bash" => "scalingo"
    zsh_completion.install "cmd/autocomplete/scripts/scalingo_complete.zsh" => "_scalingo"
  end

  test do
    expected = <<~END
      ┌───────────────────┬───────┐
      │ CONFIGURATION KEY │ VALUE │
      ├───────────────────┼───────┤
      │ region            │       │
      └───────────────────┴───────┘
    END
    assert_equal expected, shell_output("#{bin}/scalingo config")
  end
end
