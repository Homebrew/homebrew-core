class Scalingo < Formula
  desc "CLI for working with Scalingo's PaaS"
  homepage "https://doc.scalingo.com/cli"
  url "https://github.com/Scalingo/cli/archive/refs/tags/1.54.0.tar.gz"
  sha256 "c5e113edcd273d3c5fd84c8114dff09ad3b4f7b7775cde1d74dec9ef7d30054e"
  license "BSD-4-Clause"

  bottle do
    manifest_sha256 "65255021ef0eea6886fcc930ed67ffd87a1e4bb89639241b373718f4b1a33990"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "201bbb7a000f4dfda043e7807ede326fba78411942172a57201469aea88f7b54"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "201bbb7a000f4dfda043e7807ede326fba78411942172a57201469aea88f7b54"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "201bbb7a000f4dfda043e7807ede326fba78411942172a57201469aea88f7b54"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5346cbe95d96f3851c60f98f2439cc1149e3dee90eeaf8ced458600c4d70afeb"
    sha256 cellar: :any,                 x86_64_linux:      "8f5be79f52822610275579ddc631ad1e2aa5893f792e54b83b5c766bc552c241"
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
