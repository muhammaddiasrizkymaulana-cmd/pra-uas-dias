FROM nginx:alpine

# ── Build-time ARGs ──────────────────────────────────────────────
# Nilai-nilai ini HANYA dipakai untuk isi HTML saat build.
# Tidak akan tersimpan sebagai environment variable di container,
# sehingga TIDAK akan muncul di `docker inspect ... Config.Env`.
ARG SITE_NAME="TechSpace ID"
ARG TAGLINE="Platform belajar teknologi untuk generasi masa depan"
ARG LAUNCH_DATE="17 Agustus 2026"
ARG OWNER_NAME="Azka Kayyizka"
ARG CONTACT_EMAIL="hello@techspace.id"
ARG RUNTIME_ENV_VALUE="production"

# ── Runtime ENV ──────────────────────────────────────────────────
# ENV (beda dengan ARG) akan tetap tersimpan di image/container,
# sehingga BISA diakses selama container berjalan (runtime)
# dan MUNCUL di `docker inspect ... Config.Env`.
ENV RUNTIME_ENV=${RUNTIME_ENV_VALUE}

# Salin file HTML & CSS asli (tidak diubah manual)
COPY html/ /usr/share/nginx/html/

# Install tzdata sementara untuk generate waktu build sesuai zona Asia/Jakarta,
# lalu hapus lagi setelah dipakai supaya image tetap kecil.
RUN apk add --no-cache tzdata && \
    BUILD_TIME=$(TZ=Asia/Jakarta date +"%d %b %Y %H:%M WIB") && \
    sed -i \
      -e "s#SITE_NAME_PLACEHOLDER#${SITE_NAME}#g" \
      -e "s#TAGLINE_PLACEHOLDER#${TAGLINE}#g" \
      -e "s#LAUNCH_DATE_PLACEHOLDER#${LAUNCH_DATE}#g" \
      -e "s#OWNER_NAME_PLACEHOLDER#${OWNER_NAME}#g" \
      -e "s#CONTACT_EMAIL_PLACEHOLDER#${CONTACT_EMAIL}#g" \
      -e "s#RUNTIME_ENV_PLACEHOLDER#${RUNTIME_ENV_VALUE}#g" \
      -e "s#BUILD_TIME_PLACEHOLDER#${BUILD_TIME}#g" \
      /usr/share/nginx/html/index.html && \
    apk del tzdata

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
