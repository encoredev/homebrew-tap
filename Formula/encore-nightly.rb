class EncoreNightly < Formula
  desc "Encore v2 CLI for building backend applications"
  homepage "https://encore.dev"
  license "MPL-2.0"

  # Keep the bundled libraries' @rpath IDs.  Everything in the archive loads
  # them by relative paths, and some (ICU's) have no header room for the
  # absolute IDs Homebrew would write instead.
  preserve_rpath

  release_version = "2.1.0-nightly.20261217"
  checksums = {
    "aarch64-apple-darwin" => "353d123e0ccad3093fc1fe8154d0da8121a970c3ad86246ff68302ec22723814",
    "x86_64-apple-darwin" => "00e54602c4879e6484764c534b6b67daabc3886a25b54235cce4352bb09b3ff5",
    "aarch64-unknown-linux-gnu" => "223e9562214693d0c5899133db60c1aea49845ad77de49d1c75c5a494a503aca",
    "x86_64-unknown-linux-gnu" => "35c5260b4833653179cb4188cee1f75193d944a395804f95c606d4180b256f24",
  }

  arch = "aarch64"
  platform = "apple-darwin"
  on_intel do
    arch = "x86_64"
  end
  on_linux do
    platform = "unknown-linux-gnu"
  end
  target = "#{arch}-#{platform}"

  url "https://d2f391esomvqpi.cloudfront.net/v2/v#{release_version}/encore-#{target}.tar.gz"
  version release_version
  sha256 checksums.fetch(target)

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/encore" => "encore-nightly"
    executable = bin/"encore-nightly"
    if quiet_system executable, "completion", "bash"
      generate_completions_from_executable(executable, "completion")
    end

    # `git push` to an encore:// remote runs git-remote-encore, which git
    # finds on PATH by that exact name, so only one formula can link it.
    # Another Encore formula's (v1's, or another channel's) pushes the same
    # way, so it is left in place; this formula's own, from the version being
    # upgraded, is replaced.
    linked = HOMEBREW_PREFIX/"bin/git-remote-encore"
    other_formula = linked.exist? && !linked.realpath.to_s.start_with?("#{HOMEBREW_CELLAR}/#{name}/")
    bin.install_symlink libexec/"bin/git-remote-encore" unless other_formula
  end

  def caveats
    <<~EOS
      Encore downloads its optional parts, such as the Postgres local databases
      run on and each language's runtime, when an app first needs them, and
      keeps them apart from this formula. To fetch what an app needs now, run
      in the app:
        encore-nightly component add
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/encore-nightly --version")
  end
end
