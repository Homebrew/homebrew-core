class Scalingo < Formula
  desc "CLI for working with Scalingo's PaaS"
  homepage "https://doc.scalingo.com/cli"
  url "https://github.com/Scalingo/cli/archive/refs/tags/1.53.0.tar.gz"
  sha256 "b52e2fd6509a1dfe1e94e5e6440bedb0d60329acecb852e7503123b6eb1747a3"
  license "BSD-4-Clause"

  bottle do
    manifest_sha256 "099a0396fdfe03d76c4762d88b31bb091c513d20aebcd830d9a25979069380b2"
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
