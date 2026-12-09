# Digital Payment Fraud Detection — Hinglish Viva Guide

## Project ek line mein

Yeh ek educational prototype hai jo synthetic payment data par machine-learning models train karta hai, naye transaction ka risk score deta hai, aur suspicious results ko analyst dashboard mein review ke liye dikhata hai.

## Viva mein 45–60 second ka intro

“Good morning. Mera project Digital Payment Fraud Detection and Risk Scoring System hai. Iska purpose digital payment transactions ko analyse karke possible fraud ko review ke liye prioritize karna hai. Maine Python, pandas, scikit-learn, Flask, Streamlit aur SQLite use kiya hai. Project 20,000 synthetic transactions generate karta hai, Logistic Regression aur Random Forest ko train karke compare karta hai, aur higher ROC-AUC wale model se 0 se 100 tak risk score banata hai. Analyst dashboard par transaction, risk level aur simple warning signals dekh sakta hai. Yeh sirf academic prototype hai; real bank data ya real payment system se connected nahi hai, aur automatically payment block nahi karta.”

## Project ka fayda kya hai?

Real payment system mein bahut saare transactions hote hain. Analyst har transaction ko manually pehle se dekh nahi sakta. Aisa scoring system unusual transactions ko pehle review karne ke liye saamne la sakta hai. Is prototype ka demo yeh dikhata hai ki data se model, model se score, aur score se analyst alert tak ka flow kaise banaya ja sakta hai.

## System ka flow

1. `generate_data.py` 20,000 artificial transactions aur unke example fraud labels banata hai.
2. `train.py` data ko prepare karta hai, do models train karta hai, metrics aur charts banata hai, best model save karta hai, aur SQLite database banata hai.
3. `app.py` Streamlit dashboard dikhata hai. Form se naya transaction diya ja sakta hai.
4. `api.py` Flask API input validate karta hai, saved model se score karta hai, result database mein store karta hai, aur High-risk result ke liye pending alert banata hai.
5. `reasons.py` jaise “New device” aur “Location mismatch” signals ko simple English mein dikhata hai.
6. Analyst dashboard mein alerts ko **Approved**, **Blocked**, ya **Under review** mark kar sakta hai. Yeh demo record update karta hai; kisi real payment ko block nahi karta.

Short flow: **Synthetic data → training → saved model → dashboard/API → score and alert → analyst review**.

## Main files ka kaam

| File | Aasaan explanation |
|---|---|
| `generate_data.py` | Practice ke liye fake transactions banata hai. |
| `train.py` | Data par models train/evaluate karke model, database, metrics aur charts save karta hai. |
| `model.joblib` | Scoring ke liye selected trained model aur feature-column order rakhta hai. |
| `api.py` | Flask endpoints ke through transaction score karta hai aur alerts manage karta hai. |
| `app.py` | Streamlit dashboard, filters, login, score form aur model results dikhata hai. |
| `reasons.py` | Human-readable risk signals banata hai; yeh model ka complete explanation nahi hai. |
| `fraud.db` | SQLite mein demo customers, transactions, risk scores aur alerts store karta hai. |
| `model_metrics.csv` | Dono models ke precision, recall, F1 aur ROC-AUC rakhta hai. |
| `confusion_matrix.png`, `roc_curve.png` | Model evaluation ke charts hain. |
| `START_DEMO.bat` | Flask API aur dashboard ko local computer par start karke browser kholta hai. |

## Project ko bina terminal ke kaise chalayen

1. File Explorer mein project folder kholo: `OneDrive\Desktop\fraud_project`.
2. `START_DEMO.bat` par double-click karo. Browser aam taur par `http://localhost:8501` kholta hai. Startup ko thoda waqt lag sakta hai.
3. Demo analyst login: username `analyst`, password `fraud-demo`.
4. Dashboard par risk summary aur transactions dekho. Sidebar se risk level, merchant, channel, aur amount filter kar sakti ho.
5. **Check a new transaction** form mein amount aur transaction details bharo. Example ke liye amount Rs 4,500, usual amount Rs 500, hour 2, crypto merchant, UPI, 4 recent payments, aur new-device/location-mismatch/new-payee options select karke **Get risk score** dabao. Is combination se score badhne ki sambhavna hoti hai, lekin exact score model output par depend karega.
6. Result mein risk score, Low/Medium/High level, aur signal reasons dekho. Dashboard ke pending alerts area mein High-risk alert review karo.
7. **Model results** tab mein model comparison, confusion matrix aur ROC curve dekho.

Local address `localhost` hai: demo isi computer par chalta hai. Internet ya college Wi‑Fi ki zarurat nahi hoti, lekin is local setup ke liye project files aur Python environment isi computer par hone chahiye.

## Input fields ka matlab

- **Amount:** abhi ka payment amount.
- **Usual amount:** customer ke normal payment ka approximate amount. Project `amount_ratio = amount / usual_amount` nikalta hai.
- **Hour:** 0 se 23 tak payment ka samay; 0–3 ko night-time signal maana gaya hai.
- **Merchant type / Channel:** jaise grocery, travel, crypto, UPI, card, wallet.
- **New device:** device pehli baar dekha gaya hai ya nahi.
- **Location mismatch:** location customer ke usual location se alag hai ya nahi.
- **Payments in the last hour:** ek ghante mein kitne payments hue.
- **First payment to this payee:** recipient ko pehli baar payment hai ya nahi.

## Machine learning ko simple words mein samjho

- **Training data:** examples jinse model patterns seekhta hai. Is project mein examples computer ne khud synthetic rule se banaye hain.
- **Features:** model ko diye gaye input clues, jaise amount, hour, device aur merchant.
- **Label:** training example ka known answer; yahan `is_fraud` mein 1 ka matlab synthetic fraud aur 0 ka matlab synthetic legitimate transaction.
- **Train/test split:** data ka ek hissa model sikhane ke liye aur alag hissa evaluation ke liye rakha gaya hai. `train.py` mein 75% train aur 25% test hai, stratification ke saath.
- **One-hot encoding:** merchant/channel jaise text categories ko model ke liye 0/1 numeric columns mein badalna.
- **Class imbalance:** fraud examples bahut kam hain. Dataset mein fraud rate lagbhag 2.48% hai, isliye class weights aur precision/recall dekhna zaruri hai.
- **Risk score:** selected model ka fraud-class score × 100. Yeh synthetic demo ka score hai; real bank probability ki guarantee nahi.
- **Risk bands:** 0 se `<40` Low, `40` se `<70` Medium, aur `70` ya zyada High.
- **Reasons:** visible rules se nikle warning signals. Yeh batate hain kaunse clues maujood hain; yeh model ke har internal decision ka full explanation nahi hain.

## Saved model results ko kaise explain karna hai

Current `model_metrics.csv` mein Logistic Regression ka ROC-AUC `0.904` aur Random Forest ka `0.867` hai. Project higher ROC-AUC ke basis par Logistic Regression select karta hai.

| Model | Precision | Recall | F1 | ROC-AUC |
|---|---:|---:|---:|---:|
| Logistic Regression | 0.103 | 0.774 | 0.182 | 0.904 |
| Random Forest | 0.423 | 0.242 | 0.308 | 0.867 |

- **Precision:** fraud bataye gaye cases mein kitne waqai fraud label the. Logistic Regression ka precision kam hai, isliye false alerts zyada ho sakte hain.
- **Recall:** total synthetic fraud cases mein se kitne model ne pakde. Logistic Regression ka recall zyada hai.
- **F1:** precision aur recall ka combined balance.
- **ROC-AUC:** alag score thresholds par fraud ko legitimate cases se upar rank karne ki model ki ability. Isi metric par Logistic Regression jeeta; iska matlab yeh nahi ki har prediction sahi hai.
- **Confusion matrix:** actual aur predicted classes ka count. False Positive matlab legitimate example ko fraud kehna; False Negative matlab fraud example miss karna.

Viva mein honestly bolo: “Mere synthetic test data par Logistic Regression ne zyada fraud examples pakde, lekin precision low thi, isliye false alarms ka risk hai. Model ko ROC-AUC se select kiya gaya, magar threshold aur metrics ko real system mein business costs ke hisaab se validate karna padega.”

## SQLite mein kaunse tables hain?

- `customers`: synthetic customer ID aur summary.
- `transactions`: input values aur known label. Naye demo inputs ka fraud label `NULL` hota hai, kyunki unka confirmed answer maloom nahi.
- `risk_scores`: har transaction ka score, risk level aur signal reasons.
- `alerts`: High-risk review item, status, reviewer aur review time.

`transactions` aur `risk_scores` transaction ID se linked hain. `alerts` mein transaction ID se review item linked hai.

## Aam viva questions

**1. Aapke project ka main objective kya hai?**  
Possible fraud transactions ko score karke analyst review ke liye prioritize karne ka educational prototype banana.

**2. Aapne kaunsa dataset use kiya?**  
20,000 synthetic records local generator se bane. Real customer ya bank data use nahi hua.

**3. Do models kyun?**  
Logistic Regression ek simple linear baseline hai; Random Forest multiple decision trees se patterns seekhta hai. Dono ko same test split par compare kiya.

**4. Kaunsa model select hua aur kyun?**  
Logistic Regression, kyunki saved results mein ROC-AUC 0.904 tha, Random Forest ke 0.867 se zyada.

**5. Score 85 ka matlab kya hai?**  
Model ne synthetic input ko 0–100 scale par high score diya. Yeh verified 85% real-world fraud guarantee nahi hai.

**6. Alert aane ka matlab payment fraud confirm hai?**  
Nahi. Alert sirf review priority hai. Analyst ko jaanchna hota hai; prototype khud payment approve ya block nahi karta.

**7. Is project ki sabse badi limitation?**  
Data aur fraud labels synthetic hain. Real payment traffic par performance alag ho sakti hai. Isliye production mein use karne se pehle authorized real-world evaluation, security, privacy, monitoring aur threshold tuning chahiye.

**8. Future improvement kya hoga?**  
Authorized representative data par train/evaluate karna, false-alert cost ke hisaab se threshold tune karna, model monitoring aur stronger security/audit add karna.

## Yaad rakhne wali ek baat

Yeh **analyst-assist demo** hai, real bank fraud system nahi. Iska best explanation hai: “Project suspicious pattern ko review ke liye highlight karta hai; final decision human analyst ka hota hai.”
