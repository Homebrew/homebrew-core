class Barman < Formula
  include Language::Python::Virtualenv

  desc "Backup and Recovery Manager for PostgreSQL"
  homepage "https://pgbarman.org/"
  url "https://files.pythonhosted.org/packages/3a/1b/b16a799af8c27de8097896871753777f66cec29783a6b4a96b6c8a7bf02c/barman-3.21.1.tar.gz"
  sha256 "781c019457a5ba82e274be6ddf002ac879d9f3c49662985e14dc687c5941190a"
  license "GPL-3.0-or-later"
  head "https://github.com/EnterpriseDB/barman.git", branch: "REL_3_X_master"

  bottle do
    manifest_sha256 "7d317c8e5e7810e9a1c8a8ff8e2d323b2c8788dd220f1541da206522a53bc00d"
    sha256 cellar: :any, arm64_golden_gate: "34f5fd9bcee46a7826b724e0a0cdef7910d00c91464724e629128002a5a36031"
    sha256 cellar: :any, arm64_tahoe:       "76411c03b1011c3f0c4e3f804f8f7d65e524812d8dec2c73ae71b8e746279d6e"
    sha256 cellar: :any, arm64_sequoia:     "3d79491ecf47631b84437fc4c940fe2376ac614e23599e8c8eac421b8e2c365c"
    sha256 cellar: :any, arm64_linux:       "49c914276e554a0329000eeaff2dac8b6d34c065a807617d08ee4d32bc98fac9"
    sha256 cellar: :any, x86_64_linux:      "4fe71db08f1203afe86e2c3840b09303b6011c3c729d7b7832ac3059433d9b10"
  end

  depends_on "rust" => :build # for uv_build > maturin
  depends_on "libpq"
  depends_on "python@3.15"

  resource "psycopg2" do
    url "https://files.pythonhosted.org/packages/91/81/6ea19b8b28feb9405c8c87a307776614d6e404bdb98467d1ce10a39d2c1d/psycopg2-2.9.13.tar.gz"
    sha256 "d36784fc2dae69523ba4b79c7d1d1b4d6e83e87836874f111262f4db940b16a6"
  end

  resource "python-dateutil" do
    url "https://files.pythonhosted.org/packages/18/39/b3927f3616f6223832f9b760e4208e8a7c7e1dea2b4d9ad7d32a5d214c3a/python_dateutil-4.0.0.tar.gz"
    sha256 "d7295ff14fdc0f92f662100bfb6c551d160ca090f2939f1ec5b9794265c03f06"
  end

  resource "tzdata" do
    url "https://files.pythonhosted.org/packages/7a/29/6a1391d31cd00ff9e927215a224a880e1e84e826b64ba80a499e51c074d8/tzdata-2026.6.tar.gz"
    sha256 "85d2cd9c09f81f0bb29db27759fc83af4f1e620efb814f8c5bf8b4cc4feece6d"
  end

  allow_network_access! :build

  def install
    ENV.append "LDFLAGS", "-Wl,-dead_strip_dylibs" if OS.mac? # avoid openssl linkage

    virtualenv_install_with_resources
    etc.install "docs/barman.conf"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/barman --version")

    cp etc/"barman.conf", testpath
    inreplace "barman.conf", "barman_user = barman", "barman_user = #{ENV["USER"]}"
    system bin/"barman", "-c", "barman.conf", "list-servers"
  end
end
