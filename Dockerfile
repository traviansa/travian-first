FROM php:8.3-apache

# Install system dependencies
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libjpeg62-turbo-dev \
    libfreetype6-dev \
    libzip-dev \
    zip \
    unzip \
    git \
    && rm -rf /var/lib/apt/lists/*

# Configure and install PHP extensions
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
    gd \
    mysqli \
    pdo \
    pdo_mysql \
    zip

# Enable Apache modules
RUN a2enmod rewrite headers

# Set working directory
WORKDIR /var/www/html

# Copy application files
COPY . .

# Create necessary directories
RUN mkdir -p /var/www/html/var && \
    chmod -R 755 /var/www/html && \
    chmod -R 777 /var/www/html/var

# Configure Apache
RUN sed -i 's!/var/www/html!/var/www/html!g' /etc/apache2/sites-available/000-default.conf && \
    sed -i 's/Listen 80/Listen 0.0.0.0:8080/' /etc/apache2/ports.conf && \
    echo '<Directory /var/www/html>' >> /etc/apache2/conf-available/docker-php.conf && \
    echo '    AllowOverride All' >> /etc/apache2/conf-available/docker-php.conf && \
    echo '    Require all granted' >> /etc/apache2/conf-available/docker-php.conf && \
    echo '</Directory>' >> /etc/apache2/conf-available/docker-php.conf

# Expose port (Railway uses 8080)
EXPOSE 8080

# Start Apache
CMD ["apache2-foreground"]
