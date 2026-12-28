class Prestd < Formula
  desc "Simplify and accelerate development on any Postgres application, existing or new"
  homepage "https://github.com/prest/prest"
  url "https://github.com/prest/prest/archive/refs/tags/v2.8.1.tar.gz"
  sha256 "69f05016b34463de9e094d59256d2e8840d9b868b2f590adc46efc39ea3ec66c"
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
    manifest_sha256 "b33666b11b649265a646228cf220a0b7b326a7201307227c3b961af7973ae6fc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "66ad240d0b981bd60d83059e3836386ff5ea8fd8ef72f5f95380f911ab769e56"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "77b1c6f79214b58cd6051cbba4d54228ba2c171fc4532228b89d5027f47519a7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ae1dd6f4cc74b41219c1dda27e94ae4980783e814645f33ef635519811b1f26b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5a342ad64f048e6c719ee5a04e7c46761ce14df626a2335f73a01d848701f16b"
    sha256 cellar: :any,                 x86_64_linux:      "e128fae7f8273ed60b9273ceb0d992a73c846ea0a4212bbb19e44b2022b9d2fe"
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
