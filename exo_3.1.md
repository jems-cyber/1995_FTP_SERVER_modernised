# Exo 3.1 — manipulation de FTP (réponses)

## 3.1.1 netstat

Déjà, y a PAS de serveur FTP sur ma machine : `netstat -tn | grep :21` ne sort rien, personne n'écoute sur le 21. Apparemment c'est plus installé par défaut sur les linux modernes, le sujet il date de 1995 putain. Du coup j'ai lancé un petit serveur de test en python (pyftpdlib, installé dans un venv pourri) sur le port 2121, ça change rien au principe.

État de la socket serveur, au début :

```
$ netstat -tnlp | grep 2121
tcp   0   0  127.0.0.1:2121   0.0.0.0:*   LISTEN
```

Elle est en LISTEN, elle attend passivement qu'on vienne la connecter.

Première connexion avec le client ftp (user normal) :

```
tcp   127.0.0.1:47646  ->  127.0.0.1:2121   ESTABLISHED   (ftp)
tcp   127.0.0.1:2121   ->  127.0.0.1:47646  ESTABLISHED   (serveur)
```

2 sockets "en face à face", une chez le client une chez le serveur, reliées par le couple (ip, port).

Deuxième connexion pendant que la première tourne encore :

```
tcp   127.0.0.1:39440  ->  127.0.0.1:2121   ESTABLISHED
tcp   127.0.0.1:47646  ->  127.0.0.1:2121   ESTABLISHED
tcp   127.0.0.1:2121   ->  127.0.0.1:39440  ESTABLISHED
tcp   127.0.0.1:2121   ->  127.0.0.1:47646  ESTABLISHED
```

Conclusion : la socket LISTEN est toujours là, elle bouge pas, et chaque session rajoute juste sa propre socket de contrôle ESTABLISHED. C'est le truc d'accept() vu en cours je crois, la socket d'écoute sert qu'a accepter, la conversation se fait sur une nouvelle socket.

Pour le transfert : j'ai fait un RETR d'un fichier de 60 Mo avec le client en écoute sur le port 34560 (annoncé au serveur avec PORT). Pendant le transfert netstat sort ça :

```
ESTAB  127.0.0.1:34560  <->  127.0.0.1:35889   (nc)
```

La socket de données c'est celle là, le port 34560 c'est celui du client que j'avais annoncé au serveur. D'après le cours la data doit venir du port 20 côté serveur, mais ici pyftpdlib prend un port éphémère (35889) — faut que je regarde pourquoi, j'ai pas creusé. À la fin du transfert on voit aussi des CLOSE-WAIT sur le même port, c'est la fermeture de la socket de données.

## 3.1.2 Transfert de fichier sans client FTP

Version avec le serveur local, mode actif (comme dans le cours) :

Terminal A, je me mets en écoute sur le port qui va recevoir les données :
```
$ nc -l -p 34560 > recu.txt
```

Terminal B, la conversation "à la main" :
```
$ telnet 127.0.0.1 2121
220 pyftpdlib 2.2.0 ready.
USER test
331 Username ok, send password.
PASS test
230 Login successful.
TYPE I
200 Type set to: Binary.
PORT 127,0,0,1,135,0
200 Active data connection established.
RETR petit.txt
150 File status okay. About to open data connection.
QUIT
221 Goodbye.
```

et dans `recu.txt` côté terminal A il y a bien le contenu de petit.txt ("hello ftp"), donc les données sont arrivées sur la socket de données et pas sur le telnet. Le PORT : 34560 = 135\*256 + 0, les deux octets de poids fort en premier comme dit le RFC 959.

Version avec un serveur public (ftp.gnu.org) : en fait le mode actif peut plus marcher de chez moi, le serveur distant devrait se connecter sur MA machine mais y a la box/NAT devant, jamais il y arrivera. L'indice du sujet "vous aurez besoin du serveur local" ça doit être un vestige de 1995, j'ai aucune idée de comment ils faisaient pour recevoir la data avec seulement telnet... J'ai fini en mode passif : avec PASV c'est MOI qui me connecte sur un port que le serveur donne, donc la NAT dérange plus.

```
$ telnet ftp.gnu.org 21
220 GNU FTP server ready.
USER anonymous
331 Login please
PASS moi@exemple.fr
230 Login successful.
TYPE I
200 Switching to Binary mode.
PASV
227 Entering Passive Mode (0,0,0,0,103,42).
RETR welcome.msg
150 Opening BINARY mode data connection for welcome.msg (1480 bytes).
226 Transfer complete.
QUIT
221 Goodbye.
```

À côté j'avais ouvert un 2e terminal vers le port de la socket de données ($103 \times 256 + 42 = 26410) et j'ai récupéré les 1480 octets du fichier. En pleine connexion netstat montre bien une socket de plus vers le serveur (une tcp6 ESTABLISHED en plus de celle de contrôle sur le port 21), c'est la socket de données en mode passif.

Bref : contrôle = 1 socket sur 21, data = une 2e socket à chaque transfert, en mode actif c'est le serveur qui se connecte chez le client (mort avec une NAT), en passif c'est l'inverse.
