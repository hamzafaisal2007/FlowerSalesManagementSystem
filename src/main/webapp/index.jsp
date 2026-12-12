<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#fff8f3">
    <title>FloraGo | Tap. Pick. Bloom.</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/home.css">
</head>
<body>
<header class="welcome-header">
    <a class="welcome-brand" href="${pageContext.request.contextPath}/" aria-label="FloraGo home">
        <img src="${pageContext.request.contextPath}/images/logo.svg" alt="" width="52" height="52">
        <span>
            <strong>FloraGo</strong>
            <small>Tap. Pick. Bloom.</small>
        </span>
    </a>
    <nav class="welcome-nav" aria-label="Main navigation">
        <a class="nav-login" href="${pageContext.request.contextPath}/login">Sign in</a>
    </nav>
</header>

<main class="welcome-main">
    <section class="welcome-banner" aria-labelledby="welcome-title">
        <div class="welcome-copy">
            <p class="welcome-eyebrow"><span aria-hidden="true">✿</span> A LITTLE JOY, PICKED FOR YOU</p>
            <h1 id="welcome-title">Make moments more <em>beautiful.</em></h1>
            <p class="welcome-description">
                Thoughtfully picked flowers for life's little moments. Find your favorite blooms and make someone's day.
            </p>
            <a class="shop-button" href="${pageContext.request.contextPath}/shop">
                Shop <span aria-hidden="true">→</span>
            </a>
            <p class="welcome-note"><span aria-hidden="true">✦</span> Fresh-picked happiness, delivered with love</p>
        </div>

        <div class="welcome-art" role="img" aria-label="A cheerful arrangement of pink and coral flowers">
            <div class="art-sun"></div>
            <div class="flower flower--coral">
                <i class="petal"></i><i class="petal"></i><i class="petal"></i><i class="petal"></i><i class="petal"></i>
                <i class="flower-center"></i>
            </div>
            <div class="flower flower--pink">
                <i class="petal"></i><i class="petal"></i><i class="petal"></i><i class="petal"></i><i class="petal"></i>
                <i class="flower-center"></i>
            </div>
            <div class="flower flower--yellow">
                <i class="petal"></i><i class="petal"></i><i class="petal"></i><i class="petal"></i><i class="petal"></i>
                <i class="flower-center"></i>
            </div>
            <div class="art-stem stem--one"></div>
            <div class="art-stem stem--two"></div>
            <div class="art-stem stem--three"></div>
            <div class="art-leaf leaf--one"></div>
            <div class="art-leaf leaf--two"></div>
            <div class="art-vase"></div>
            <div class="art-caption"><span aria-hidden="true">✿</span> Picked with love</div>
        </div>
        <div class="banner-decoration decoration--top" aria-hidden="true">✿</div>
        <div class="banner-decoration decoration--bottom" aria-hidden="true">✦</div>
    </section>
</main>
</body>
</html>
