class Prestd < Formula
  desc "Simplify and accelerate development on any Postgres application, existing or new"
  homepage "https://github.com/prest/prest"
  url "https://github.com/prest/prest/archive/refs/tags/v2.7.0.tar.gz"
  sha256 "1e29a58880fb2c89389f9e9ec13f8c324249e7c3051cb22ac14fb0095b4a7959"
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
    manifest_sha256 "ce173765e4cb186d79ce87e5797e179e0bb14169b140acb5d73115409f5715d5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c182341d3272a422a7632f6ba01dfd8d5226ee25ab13afb1b304253ca53a8956"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5a7ce2825a0a78bf74d0537ca3733a9865949cbc5c9870649c2adaf05eaf1e30"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c0ecf1d89bd1e4f2f6ef3aa412eb82a3b5a1ed72bd7298b80140651bff6d895"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8851ede15d141db01ddb42cb78c16949f57fbee53994c217bfda8aaa55d80d4b"
    sha256 cellar: :any,                 x86_64_linux:      "d5ee9b7bd6200efe55e2c40d0e482c75ff537b722016069ae72d3dc754ae348d"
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
