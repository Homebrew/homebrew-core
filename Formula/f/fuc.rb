class Fuc < Formula
  desc "Modern, performance focused unix commands"
  homepage "https://github.com/supercilex/fuc"
  url "https://github.com/supercilex/fuc/archive/refs/tags/3.3.0.tar.gz"
  sha256 "1eeb1d9098bd1b493054d9683873712de5555b509025bcba0dd2598918a9655d"
  license "Apache-2.0"
  head "https://github.com/supercilex/fuc.git", branch: "master"

  bottle do
    manifest_sha256 "ce608d17e2e3449bbd9e8f0e16b02ea7c36dc14dcd16623c46c34f73b9ccff0a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0998f416beecf272dba3eca5bc48ba2e725632b0053ae5e876c34336ff64b9fa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bf5456771dc80d754f201ecabef7223263cc6338a4af4dc282896c278fc12969"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a7851ca0ce1916313eaff984504fc482040a18cea39422ec371083d4236fc998"
    sha256 cellar: :any,                 arm64_linux:       "090a1f7928a8a0295d8450bab5d0feddd915f2c50cffe8b75032301a98edf3c3"
    sha256 cellar: :any,                 x86_64_linux:      "602e1dc349c904f66ef75a29ef56cbdfe1d65c2087d9e380e9574dac328e4bc2"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "cpz")
    system "cargo", "install", *std_cargo_args(path: "rmz")
  end

  test do
    system bin/"cpz", test_fixtures("test.png"), testpath/"test.png"
    system bin/"rmz", testpath/"test.png"

    assert_match "cpz #{version}", shell_output("#{bin}/cpz --version")
    assert_match "rmz #{version}", shell_output("#{bin}/rmz --version")
  end
end
