class Prestd < Formula
  desc "Simplify and accelerate development on any Postgres application, existing or new"
  homepage "https://github.com/prest/prest"
  url "https://github.com/prest/prest/archive/refs/tags/v2.8.2.tar.gz"
  sha256 "14c2474ffb634be19fb2dbf03fd97da5cf28871e8457e989a22a73ec5337fca8"
  license "MIT"
  head "https://github.com/prest/prest.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f36e04e5a0e17d93fea8fc09d7ec2f3f6e57279ddd1cc3485c9c28abb93f6a7b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8392f0552db3caec09c03f279028989d0580630d711e0a28a4feffc8f2b35f41"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bf34194669b83bba913909a8e56d14e085b5c49722d318f9a6dec2badb37acb6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "32bcb5999f97be8fb6dafd0cfe5ec3d9694039cb147267f397da7d1c047c3ce6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7cb8d4d71c04702e0583af1fc67935d55ece67e3521476192dc70f709892bcb8"
    sha256 cellar: :any,                 x86_64_linux:      "2083190718915e5d3464f3f434acfbafeef98cde2e7916057f6e57ebd16ee4c8"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/prest/prest/v#{version.major}/helpers.PrestVersionNumber=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/prestd"

    generate_completions_from_executable(bin/"prestd", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"prest.toml").write <<~TOML
      [jwt]
      default = false

      [pg]
      host = "127.0.0.1"
      user = "prest"
      pass = "prest"
      port = 5432
      database = "prest"
    TOML

    output = shell_output("#{bin}/prestd migrate up --path .", 1)
    assert_match "connect: connection refused", output

    assert_match version.to_s, shell_output("#{bin}/prestd version")
  end
end
