class Tock < Formula
  desc "Powerful time tracking tool for the command-line"
  homepage "https://github.com/kriuchkov/tock"
  url "https://github.com/kriuchkov/tock/archive/refs/tags/v2.5.0.tar.gz"
  sha256 "e1bcdf6cc2a1b642b6acc3084902ab33cc32334f7bd20207f2ef0dc06ae94586"
  license "GPL-3.0-or-later"
  head "https://github.com/kriuchkov/tock.git", branch: "master"

  bottle do
    manifest_sha256 "67cfaabcb0d63d150e63ef2058eb480840926deac53f629da13b435e95248546"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "221b7a774affdeb83d48d9764682510cb263352c10b510ffd54a9362104ba4be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8fb4f04413e5fe7ef9dece8ec53cbdfbf417e4abfc1e594765626a3e982b26c0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dacf74c3cde7240790338a27a3c4b86756e926f7d8e9f5584012226d25ede002"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3cd7eba92ef846229117c6e7d1eef685b935c90e13bc37b7a42a5d184b071ba0"
    sha256 cellar: :any,                 x86_64_linux:      "60c13d6e0defd365e51d58ab4fd5d8db7f9f8ebaad073a1bcc8db89f584b5fe6"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/kriuchkov/tock/internal/app/commands.version=#{version}
      -X github.com/kriuchkov/tock/internal/app/commands.commit=#{tap.user}
      -X github.com/kriuchkov/tock/internal/app/commands.date=#{Date.today}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/tock"

    generate_completions_from_executable(bin/"tock", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tock --version")
    assert_match "No currently running activities", shell_output("#{bin}/tock current")
  end
end
