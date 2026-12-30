class Papeer < Formula
  desc "Convert websites into eBooks and Markdown"
  homepage "https://papeer.tech"
  url "https://github.com/lapwat/papeer/archive/refs/tags/v0.9.6.tar.gz"
  sha256 "b4ccdfd5f097b6e58d287d51bfd7a24b2e76f754c6ec396c2c16feb0077f60f4"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "a3dbcdb17cde977742b0bf100598b6b50502a8144b4ec40fb858ab8ba3bcea44"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3f8caf83e7f0ca90db756b841e8e37dbc10537cea732802e770d5eb7799e44c7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3f8caf83e7f0ca90db756b841e8e37dbc10537cea732802e770d5eb7799e44c7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3f8caf83e7f0ca90db756b841e8e37dbc10537cea732802e770d5eb7799e44c7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1ebaa24e5576dbfecffa7415edb2d1ded92ac65d9fca3811d389d92d392c243b"
    sha256 cellar: :any,                 x86_64_linux:      "1740f62ba7926743c4dd5008b437d246eb4ced826a97e780f5cb36246d27d8bc"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args

    generate_completions_from_executable(bin/"papeer", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/papeer version")

    output = shell_output("#{bin}/papeer list https://12factor.net/ --selector='section.concrete>article>h2>a'")
    assert_match "8  VIII. Concurrency", output
  end
end
